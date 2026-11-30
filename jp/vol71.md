---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第71部　相関・統括・防御の判断のエージェント"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第71部です。第70部で、ログの分析と脅威の分析の2つのエージェントを作りました。ここでは、次のエージェントを作ります。

| エージェント | 役割 |
|---|---|
| `IncidentCorrelationAgent` | 複数のイベントを、時刻・エージェント・分類で関連づける。LLM を使わない決まった処理 |
| `SecurityAnalysisOrchestrator` | 相関と AI の分析をまとめる（分析の統括） |
| `DefensePolicyAgent` | AI の提案をそのまま信じず、サーバーの側の規則で判断する |

どのエージェントも、防御の操作・IP の遮断・通知・DB への保存は行いません。既存の API・DB・設定・サービスも変えません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（`192.168.0.221`、root。`aidefense` でログインしたときは `sudo -i` で root になる）

# 第1章　イベントの相関のエージェント

## 1.1　使える項目

> **実行先：VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== 1. WAZUH EVENT CONVERSION ====="
sed -n '1,280p' "$ROOT/app/services/wazuh_relay.py"

echo
echo "===== 2. SECURITY EVENT MODEL ====="
sed -n '1,240p' "$ROOT/app/schemas/security_event.py"

echo
echo "===== 3. WAZUH ANALYSIS REQUEST ====="
sed -n '1,220p' "$ROOT/app/schemas/wazuh.py"

echo
echo "===== 4. EXISTING TIME AND IP CORRELATION LOGIC ====="
grep -RInE 'observed_at|source_ip|destination_ip|agent_id|event_category|timeframe|correlat' \
  "$ROOT/app" --include='*.py' 2>/dev/null | head -200 || true

echo
echo "===== 5. PYTHON RUNTIME ====="
"$ROOT/venv/bin/python" --version

echo
echo "READ_ONLY=YES"
echo "FILES_MODIFIED=NO"
echo "DATABASE_CONTENT_READ=NO"
echo "SERVICE_RESTARTED=NO"
```

`SecurityEvent` には時刻・送り元の IP・宛先の IP・エージェントの ID・分類がありますが、いまの Wazuh の変換は `timestamp`・ルールの情報・グループ・`agent.id` だけを使い、IP アドレスは渡していません（第48部で7項目に絞ったため）。**いまの Wazuh のイベントだけでは、IP アドレスによる相関はできません。** 使える項目だけで相関します。

| 項目 | 最初の仕様 |
|---|---|
| 相関の鍵 | 同じ `agent_id` で、同じ `event_category` |
| 時間の窓 | 最初のイベントから10分以内 |
| 最小のイベントの数 | 2件 |
| 時刻 | タイムゾーン付きの `observed_at`（UTC にそろえる） |
| IP による相関 | いまは使わない |
| 出力 | インシデントの候補、含まれるイベントの ID、時刻の範囲 |

`agent_id` が無いイベントは、誤って関連づけないように対象外にします。10分は今回の最初の設計の値です。

## 1.2　作る

`app/agents/incident_correlation.py` と `tests/test_incident_correlation_agent.py` を新しく作ります。

> **実行先：VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager
AGENT="$ROOT/app/agents/incident_correlation.py"
TEST="$ROOT/tests/test_incident_correlation_agent.py"

echo "===== VM230: INCIDENT CORRELATION AGENT CREATION ====="

# Prevent accidental overwrite.
if [ -e "$AGENT" ] || [ -e "$TEST" ]; then
    echo "ABORT: one or both target files already exist."
    exit 1
fi

cat > "$AGENT" <<'PY'
"""Deterministic, read-only security event correlation agent."""

from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from uuid import UUID

from app.schemas.analysis import AIAnalysisRequest


@dataclass(frozen=True, slots=True)
class IncidentCluster:
    """A candidate cluster of related security events."""

    agent_id: str
    event_category: str
    event_ids: tuple[UUID, ...]
    started_at: datetime
    ended_at: datetime


@dataclass(frozen=True, slots=True)
class IncidentCorrelationResult:
    """Correlation output; no defensive action is performed."""

    clusters: tuple[IncidentCluster, ...]
    uncorrelated_event_ids: tuple[UUID, ...]


class IncidentCorrelationError(ValueError):
    """Raised when the input cannot be correlated safely."""


class IncidentCorrelationAgent:
    """Group events by agent and category within a fixed time window."""

    def __init__(self, window: timedelta = timedelta(minutes=10)) -> None:
        if window <= timedelta(0):
            raise ValueError("correlation window must be positive")
        self._window = window

    def analyze(self, request: AIAnalysisRequest) -> IncidentCorrelationResult:
        events = request.events
        if not events:
            raise IncidentCorrelationError("request contains no security events")

        event_ids = [event.event_id for event in events]
        if len(event_ids) != len(set(event_ids)):
            raise IncidentCorrelationError("request contains duplicate event IDs")

        grouped: dict[tuple[str, str], list[tuple[datetime, UUID]]] = {}
        uncorrelated: list[UUID] = []

        for event in events:
            if event.agent_id is None or not str(event.agent_id).strip():
                uncorrelated.append(event.event_id)
                continue

            observed_at = event.observed_at
            if observed_at.tzinfo is None or observed_at.utcoffset() is None:
                raise IncidentCorrelationError(
                    "event timestamp must be timezone-aware"
                )

            key = (str(event.agent_id), str(event.event_category))
            grouped.setdefault(key, []).append(
                (observed_at.astimezone(timezone.utc), event.event_id)
            )

        clusters: list[IncidentCluster] = []

        for (agent_id, category), items in grouped.items():
            items.sort(key=lambda item: (item[0], str(item[1])))
            index = 0

            while index < len(items):
                start_time = items[index][0]
                end_limit = start_time + self._window
                bucket: list[tuple[datetime, UUID]] = []

                while index < len(items) and items[index][0] <= end_limit:
                    bucket.append(items[index])
                    index += 1

                if len(bucket) >= 2:
                    clusters.append(
                        IncidentCluster(
                            agent_id=agent_id,
                            event_category=category,
                            event_ids=tuple(item[1] for item in bucket),
                            started_at=bucket[0][0],
                            ended_at=bucket[-1][0],
                        )
                    )
                else:
                    uncorrelated.extend(item[1] for item in bucket)

        clusters.sort(
            key=lambda cluster: (
                cluster.started_at,
                cluster.agent_id,
                cluster.event_category,
                tuple(str(event_id) for event_id in cluster.event_ids),
            )
        )
        uncorrelated.sort(key=str)

        return IncidentCorrelationResult(
            clusters=tuple(clusters),
            uncorrelated_event_ids=tuple(uncorrelated),
        )
PY

cat > "$TEST" <<'PY'
"""Unit tests for deterministic incident correlation."""

import unittest
from datetime import datetime, timedelta, timezone
from uuid import uuid4

from app.agents.incident_correlation import (
    IncidentCorrelationAgent,
    IncidentCorrelationError,
)
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.events import SecurityEvent


def make_event(
    *,
    minutes: int,
    agent_id: str | None = "agent-1",
    category: str = "authentication",
    observed_at: datetime | None = None,
) -> SecurityEvent:
    timestamp = observed_at or (
        datetime(2026, 11, 24, 12, 0, tzinfo=timezone.utc)
        + timedelta(minutes=minutes)
    )
    return SecurityEvent(
        event_id=uuid4(),
        source="wazuh",
        observed_at=timestamp,
        severity="low",
        agent_id=agent_id,
        event_category=category,
        event_summary="Synthetic correlation test event",
    )


def make_request(events: list[SecurityEvent]) -> AIAnalysisRequest:
    return AIAnalysisRequest(events=events)


class TestIncidentCorrelationAgent(unittest.TestCase):
    def setUp(self) -> None:
        self.agent = IncidentCorrelationAgent()

    def test_correlates_same_agent_and_category_within_ten_minutes(self):
        first = make_event(minutes=0)
        second = make_event(minutes=10)

        result = self.agent.analyze(make_request([first, second]))

        self.assertEqual(len(result.clusters), 1)
        cluster = result.clusters[0]
        self.assertEqual(cluster.agent_id, "agent-1")
        self.assertEqual(cluster.event_category, "authentication")
        self.assertEqual(set(cluster.event_ids), {first.event_id, second.event_id})
        self.assertEqual(len(result.uncorrelated_event_ids), 0)

    def test_does_not_chain_events_beyond_ten_minute_anchor_window(self):
        first = make_event(minutes=0)
        second = make_event(minutes=9)
        third = make_event(minutes=18)

        result = self.agent.analyze(make_request([first, second, third]))

        self.assertEqual(len(result.clusters), 1)
        self.assertEqual(
            set(result.clusters[0].event_ids),
            {first.event_id, second.event_id},
        )
        self.assertEqual(result.uncorrelated_event_ids, (third.event_id,))

    def test_does_not_correlate_different_agents_or_categories(self):
        events = [
            make_event(minutes=0, agent_id="agent-1", category="authentication"),
            make_event(minutes=1, agent_id="agent-2", category="authentication"),
            make_event(minutes=2, agent_id="agent-1", category="database"),
        ]

        result = self.agent.analyze(make_request(events))

        self.assertEqual(len(result.clusters), 0)
        self.assertEqual(
            set(result.uncorrelated_event_ids),
            {event.event_id for event in events},
        )

    def test_events_without_agent_id_remain_uncorrelated(self):
        first = make_event(minutes=0, agent_id=None)
        second = make_event(minutes=1, agent_id=None)

        result = self.agent.analyze(make_request([first, second]))

        self.assertEqual(len(result.clusters), 0)
        self.assertEqual(
            set(result.uncorrelated_event_ids),
            {first.event_id, second.event_id},
        )

    def test_normalizes_timezone_before_comparison(self):
        first = make_event(
            minutes=0,
            observed_at=datetime(2026, 11, 24, 12, 0, tzinfo=timezone.utc),
        )
        second = make_event(
            minutes=1,
            observed_at=datetime(
                2026, 11, 24, 21, 1,
                tzinfo=timezone(timedelta(hours=9)),
            ),
        )

        result = self.agent.analyze(make_request([first, second]))

        self.assertEqual(len(result.clusters), 1)
        self.assertEqual(
            result.clusters[0].ended_at - result.clusters[0].started_at,
            timedelta(minutes=1),
        )

    def test_rejects_duplicate_event_ids(self):
        event = make_event(minutes=0)
        duplicate = event.model_copy()

        with self.assertRaisesRegex(
            IncidentCorrelationError, "duplicate event IDs"
        ):
            self.agent.analyze(make_request([event, duplicate]))

    def test_rejects_non_positive_window(self):
        with self.assertRaises(ValueError):
            IncidentCorrelationAgent(window=timedelta(0))


if __name__ == "__main__":
    unittest.main()
PY

chown root:ai-defense "$AGENT"
chmod 0640 "$AGENT"
chown root:root "$TEST"
chmod 0640 "$TEST"

echo
echo "--- 1. Created files ---"
stat -c '%n | %U:%G | %a | %s bytes' "$AGENT" "$TEST"

echo
echo "--- 2. Run incident correlation tests ---"
cd "$ROOT"
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
    discover -s "$ROOT/tests" \
    -p 'test_incident_correlation_agent.py' -v

echo
echo "--- 3. Run complete unit test suite ---"
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
    discover -s "$ROOT/tests" \
    -p 'test_*.py' -v

echo
echo "INCIDENT_CORRELATION_TEST_RUN_COMPLETE"
```

テストのファイルが読み込むモジュールの名前が実際と違い、読み込みで失敗しました。

```text
ModuleNotFoundError: No module named 'app.schemas.events'
```

## 1.3　テストの読み込みを直す

`SecurityEvent` は `app.schemas.security_event` にあります。

```python
from app.schemas.security_event import SecurityEvent
```

テストのファイルの読み込みの1行だけを直します。エージェントの本体・API・DB・サービスには触れません。

> **実行先：VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager
TEST="$ROOT/tests/test_incident_correlation_agent.py"

echo "===== VM230: FIX SECURITY EVENT TEST IMPORT ====="

echo
echo "--- 1. Verify current import ---"
grep -n 'app.schemas.*SecurityEvent' "$TEST"

echo
echo "--- 2. Apply the one-line import correction ---"
sed -i \
  's/from app\.schemas\.events import SecurityEvent/from app.schemas.security_event import SecurityEvent/' \
  "$TEST"

chown root:root "$TEST"
chmod 0640 "$TEST"

echo
echo "--- 3. Verify corrected import ---"
grep -n 'app.schemas.*SecurityEvent' "$TEST"

echo
echo "--- 4. Run incident correlation tests ---"
cd "$ROOT"
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  discover -s "$ROOT/tests" \
  -p 'test_incident_correlation_agent.py' -v

echo
echo "--- 5. Run complete unit test suite ---"
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  discover -s "$ROOT/tests" \
  -p 'test_*.py' -v

echo
echo "--- 6. Confirm file metadata ---"
stat -c '%n | %U:%G | %a | %s bytes' "$TEST"

echo
echo "INCIDENT_CORRELATION_IMPORT_FIX_COMPLETE"
```

| エージェント | テスト |
|---|---:|
| `LogAnalysisAgent` | 2件 合格 |
| `ThreatAnalysisAgent` | 5件 合格 |
| `IncidentCorrelationAgent` | 7件 合格 |

合わせて14件すべて合格でした。確かめた仕様は、同じエージェント・同じ分類のイベントを10分以内で関連づける、タイムゾーンを UTC にそろえる、10分を超えて数珠つなぎにしない、`agent_id` が無いイベントは対象外、イベントの ID の重なりを拒む、防御の操作をしない、です。

# 第2章　分析を統括するエージェント

## 2.1　設計

> **実行先：VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager

echo "===== VM230: ORCHESTRATOR DESIGN DISCOVERY ====="

echo
echo "--- 1. Agent source files ---"
for f in \
  "$ROOT/app/agents/log_analysis.py" \
  "$ROOT/app/agents/threat_analysis.py" \
  "$ROOT/app/agents/incident_correlation.py"; do
  echo "### $f"
  sed -n '1,260p' "$f"
done

echo
echo "--- 2. Analysis schemas ---"
for f in \
  "$ROOT/app/schemas/analysis.py" \
  "$ROOT/app/schemas/analysis_proposal.py" \
  "$ROOT/app/schemas/security_event.py"; do
  echo "### $f"
  sed -n '1,280p' "$f"
done

echo
echo "--- 3. Existing orchestration / agent references ---"
grep -R -n -E \
  'Orchestrator|orchestrat|ThreatAnalysisAgent|IncidentCorrelationAgent|LogAnalysisAgent' \
  "$ROOT/app" --include='*.py' || true

echo
echo "--- 4. Existing tests inventory ---"
find "$ROOT/tests" -maxdepth 1 -type f -name 'test_*.py' -printf '%f\n' | sort

echo
echo "--- 5. API call paths (source only) ---"
sed -n '1,260p' "$ROOT/app/api/analysis.py"
sed -n '1,300p' "$ROOT/app/api/wazuh.py"

echo
echo "ORCHESTRATOR_DESIGN_DISCOVERY_COMPLETE"
```

`ThreatAnalysisAgent` は、中で `LogAnalysisAgent` を呼びます。統括のエージェントから両方を別々に呼ぶと、AI の分析が2回行われてしまいます。そこで次のようにします。

1. 相関の分析を先に行う
2. `ThreatAnalysisAgent` を1回だけ呼ぶ（中で `LogAnalysisAgent` が動く）
3. 両方の結果をまとめて返す
4. どちらかが失敗したら例外を伝え、不完全な結果を成功として扱わない
5. 防御の操作・IP の遮断・通知・DB への保存はしない

## 2.2　作って試す

`app/agents/security_analysis_orchestrator.py` と `tests/test_security_analysis_orchestrator.py` を新しく作ります。

> **実行先：VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager
AGENT="$ROOT/app/agents/security_analysis_orchestrator.py"
TEST="$ROOT/tests/test_security_analysis_orchestrator.py"

echo "===== VM230: SECURITY ANALYSIS ORCHESTRATOR CREATION ====="

# Do not overwrite existing files.
if [ -e "$AGENT" ] || [ -e "$TEST" ]; then
    echo "ABORT: one or both target files already exist."
    exit 1
fi

cat > "$AGENT" <<'PY'
"""Read-only orchestrator for security event analysis."""

from dataclasses import dataclass

from app.agents.incident_correlation import (
    IncidentCorrelationAgent,
    IncidentCorrelationResult,
)
from app.agents.threat_analysis import ThreatAnalysisAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal


@dataclass(frozen=True, slots=True)
class SecurityAnalysisResult:
    """Combined AI analysis and deterministic correlation results."""

    proposal: AIAnalysisProposal
    correlation: IncidentCorrelationResult


class SecurityAnalysisOrchestrator:
    """Coordinate correlation and threat analysis without taking action."""

    def __init__(
        self,
        correlation_agent: IncidentCorrelationAgent | None = None,
        threat_agent: ThreatAnalysisAgent | None = None,
    ) -> None:
        self._correlation_agent = (
            correlation_agent or IncidentCorrelationAgent()
        )
        self._threat_agent = threat_agent or ThreatAnalysisAgent()

    async def analyze(
        self,
        request: AIAnalysisRequest,
    ) -> SecurityAnalysisResult:
        # Correlation is deterministic and runs before the AI analysis.
        correlation = self._correlation_agent.analyze(request)

        # ThreatAnalysisAgent delegates to LogAnalysisAgent internally.
        # Call it once only to avoid duplicate AI analysis.
        proposal = await self._threat_agent.analyze(request)

        return SecurityAnalysisResult(
            proposal=proposal,
            correlation=correlation,
        )
PY

cat > "$TEST" <<'PY'
"""Unit tests for SecurityAnalysisOrchestrator."""

import unittest
from unittest.mock import AsyncMock, Mock
from uuid import uuid4

from app.agents.incident_correlation import (
    IncidentCorrelationResult,
)
from app.agents.security_analysis_orchestrator import (
    SecurityAnalysisOrchestrator,
)
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.schemas.security_event import SecurityEvent


def make_request() -> AIAnalysisRequest:
    event = SecurityEvent(
        source="wazuh",
        severity="low",
        event_category="authentication",
        event_summary="Synthetic orchestrator test event",
    )
    return AIAnalysisRequest(events=[event])


def make_proposal(request: AIAnalysisRequest) -> AIAnalysisProposal:
    return AIAnalysisProposal(
        summary="Synthetic test analysis",
        severity="low",
        confidence=0.8,
        evidence_event_ids=[request.events[0].event_id],
        recommended_action=RecommendedAction.NO_ACTION,
        reasoning="Synthetic unit-test reasoning",
    )


class TestSecurityAnalysisOrchestrator(unittest.IsolatedAsyncioTestCase):
    def setUp(self) -> None:
        self.request = make_request()
        self.proposal = make_proposal(self.request)
        self.correlation_result = IncidentCorrelationResult(
            clusters=(),
            uncorrelated_event_ids=(self.request.events[0].event_id,),
        )

        self.correlation_agent = Mock()
        self.correlation_agent.analyze.return_value = self.correlation_result

        self.threat_agent = Mock()
        self.threat_agent.analyze = AsyncMock(return_value=self.proposal)

        self.orchestrator = SecurityAnalysisOrchestrator(
            correlation_agent=self.correlation_agent,
            threat_agent=self.threat_agent,
        )

    async def test_returns_combined_analysis_and_correlation(self):
        result = await self.orchestrator.analyze(self.request)

        self.assertIs(result.proposal, self.proposal)
        self.assertIs(result.correlation, self.correlation_result)
        self.correlation_agent.analyze.assert_called_once_with(self.request)
        self.threat_agent.analyze.assert_awaited_once_with(self.request)

    async def test_propagates_threat_analysis_failure(self):
        self.threat_agent.analyze.side_effect = RuntimeError(
            "synthetic threat analysis failure"
        )

        with self.assertRaisesRegex(
            RuntimeError, "synthetic threat analysis failure"
        ):
            await self.orchestrator.analyze(self.request)

        self.correlation_agent.analyze.assert_called_once_with(self.request)
        self.threat_agent.analyze.assert_awaited_once_with(self.request)

    async def test_propagates_correlation_failure_without_ai_call(self):
        self.correlation_agent.analyze.side_effect = ValueError(
            "synthetic correlation failure"
        )

        with self.assertRaisesRegex(
            ValueError, "synthetic correlation failure"
        ):
            await self.orchestrator.analyze(self.request)

        self.correlation_agent.analyze.assert_called_once_with(self.request)
        self.threat_agent.analyze.assert_not_awaited()

    async def test_calls_threat_agent_only_once(self):
        await self.orchestrator.analyze(self.request)

        self.threat_agent.analyze.assert_awaited_once()
        self.assertEqual(self.threat_agent.analyze.await_count, 1)


if __name__ == "__main__":
    unittest.main()
PY

chown root:ai-defense "$AGENT"
chmod 0640 "$AGENT"
chown root:root "$TEST"
chmod 0640 "$TEST"

echo
echo "--- 1. Created files ---"
stat -c '%n | %U:%G | %a | %s bytes' "$AGENT" "$TEST"

echo
echo "--- 2. Run orchestrator tests ---"
cd "$ROOT"
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
    discover -s "$ROOT/tests" \
    -p 'test_security_analysis_orchestrator.py' -v

echo
echo "--- 3. Run complete unit test suite ---"
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
    discover -s "$ROOT/tests" \
    -p 'test_*.py' -v

echo
echo "SECURITY_ANALYSIS_ORCHESTRATOR_TEST_RUN_COMPLETE"
```

| テストの対象 | 結果 |
|---|---:|
| `IncidentCorrelationAgent` | 7件 合格 |
| `LogAnalysisAgent` | 2件 合格 |
| `ThreatAnalysisAgent` | 5件 合格 |
| `SecurityAnalysisOrchestrator` | 4件 合格 |
| 合計 | 18件 合格・0件 失敗 |

AI の分析は1回だけ行われ、相関の分析が失敗したときは AI の分析を行わず、AI の分析が失敗したときは例外を伝えることを確かめました。

# 第3章　防御の判断のエージェント

## 3.1　既存の方針と操作の定義

> **実行先：VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: DEFENSE POLICY AGENT DISCOVERY ====="

echo
echo "--- 1. Policy directory inventory ---"
find "$ROOT/app/policies" -maxdepth 3 -type f -printf '%p | %s bytes\n' 2>/dev/null | sort || true

echo
echo "--- 2. Action and policy schemas ---"
for f in \
  "$ROOT/app/schemas/action.py" \
  "$ROOT/app/schemas/analysis_proposal.py" \
  "$ROOT/app/schemas/security_event.py"; do
  if [ -f "$f" ]; then
    echo "### $f"
    sed -n '1,300p' "$f"
  fi
done

echo
echo "--- 3. Policy and approval references ---"
grep -R -n -E \
  'ApprovalStatus|ActionProposal|TEMPORARY_BLOCK_IP|requires_human_approval|policy|approve|reject|ttl_seconds|target_ip' \
  "$ROOT/app" --include='*.py' || true

echo
echo "--- 4. Existing agent inventory ---"
find "$ROOT/app/agents" -maxdepth 1 -type f -name '*.py' -printf '%f\n' | sort

echo
echo "--- 5. Existing test inventory ---"
find "$ROOT/tests" -maxdepth 1 -type f -name 'test_*.py' -printf '%f\n' | sort

echo
echo "--- 6. Main application registration (source only) ---"
sed -n '1,280p' "$ROOT/app/main.py"

echo
echo "DEFENSE_POLICY_DISCOVERY_COMPLETE"
```

| 項目 | 既存の規則 |
|---|---|
| IP の遮断の対象 | グローバルの IP だけ |
| TTL | 1〜900秒 |
| 証拠 | 別々のイベントの ID が2件以上 |
| 承認 | 必須 |
| 最初の承認の状態 | `PENDING` |
| AI の承認の判断 | サーバーの側の方針が優先 |

`app/policies/` は空で、`DefensePolicyAgent` はまだありませんでした。

## 3.2　設計

`DefensePolicyAgent` は、AI の提案を `ActionProposal` に変える前に、独立に判断します。どちらの結果でも、このエージェント自身は防御の操作をしません。

| AI の提案 | 判断 |
|---|---|
| `NO_ACTION` | 操作を作らない |
| `MONITOR`・`HUMAN_REVIEW` | 既存の `ActionType` に当たる値が無いので、安全の側に倒して拒む |
| `COLLECT_EVIDENCE`・`NOTIFY` | 提案を作る |
| `TEMPORARY_BLOCK_IP` | IP・TTL・証拠の ID・相関の結果を確かめ、必ず `PENDING` にする |

IP の遮断は、さらに次をすべて満たすときだけ許します。

- 2件以上の証拠が、同じ相関のまとまり（クラスタ）に入っている
- 重大度が `high` か `critical`
- 信頼度が `0.90` 以上

これは防御の方針の側の決まった基準で、AI の承認の印では変えられません。

## 3.3　作って試す

`app/agents/defense_policy.py` と `tests/test_defense_policy_agent.py` の2つのファイルを作り、境目の条件も試すスクリプトです。

> **実行先：VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager
test "$(id -u)" -eq 0
test -d "$ROOT/app/agents"
test -d "$ROOT/tests"
getent group ai-defense >/dev/null

cat > "$ROOT/app/agents/defense_policy.py" <<'PY'
from dataclasses import dataclass

from app.agents.incident_correlation import IncidentCorrelationResult
from app.schemas.action import ActionProposal, ActionType, ApprovalStatus
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction


@dataclass(frozen=True, slots=True)
class DefensePolicyDecision:
    allowed: bool
    reason: str
    action_proposal: ActionProposal | None = None


class DefensePolicyAgent:
    """Apply deterministic server-side policy; never execute defensive actions."""

    BLOCK_MIN_CONFIDENCE = 0.90
    BLOCK_SEVERITIES = frozenset({"high", "critical"})

    def evaluate(
        self,
        proposal: AIAnalysisProposal,
        request: AIAnalysisRequest,
        correlation: IncidentCorrelationResult,
    ) -> DefensePolicyDecision:
        request_ids = [event.event_id for event in request.events]
        if not request_ids or len(request_ids) != len(set(request_ids)):
            return DefensePolicyDecision(False, "request events are empty or contain duplicate IDs")

        cluster_ids = [
            event_id
            for cluster in correlation.clusters
            for event_id in cluster.event_ids
        ]
        uncorrelated_ids = list(correlation.uncorrelated_event_ids)
        correlation_ids = cluster_ids + uncorrelated_ids

        if len(correlation_ids) != len(set(correlation_ids)):
            return DefensePolicyDecision(False, "correlation result contains duplicate event IDs")
        if not set(correlation_ids).issubset(set(request_ids)):
            return DefensePolicyDecision(False, "correlation result contains unknown event IDs")

        evidence_ids = proposal.evidence_event_ids
        if not evidence_ids or len(evidence_ids) != len(set(evidence_ids)):
            return DefensePolicyDecision(False, "evidence IDs are empty or contain duplicates")
        if not set(evidence_ids).issubset(set(request_ids)):
            return DefensePolicyDecision(False, "proposal references unknown evidence events")
        if not set(evidence_ids).issubset(set(correlation_ids)):
            return DefensePolicyDecision(False, "proposal evidence is absent from correlation result")

        action = proposal.recommended_action
        if action == RecommendedAction.NO_ACTION:
            return DefensePolicyDecision(True, "no action required")

        action_mapping = {
            RecommendedAction.NOTIFY: ActionType.NOTIFY,
            RecommendedAction.COLLECT_EVIDENCE: ActionType.COLLECT_EVIDENCE,
            RecommendedAction.TEMPORARY_BLOCK_IP: ActionType.TEMPORARY_BLOCK_IP,
        }
        action_type = action_mapping.get(action)
        if action_type is None:
            return DefensePolicyDecision(False, f"unsupported action type: {action.value}")

        if action == RecommendedAction.TEMPORARY_BLOCK_IP:
            if proposal.severity not in self.BLOCK_SEVERITIES:
                return DefensePolicyDecision(False, "IP blocking requires high or critical severity")
            if proposal.confidence < self.BLOCK_MIN_CONFIDENCE:
                return DefensePolicyDecision(False, "IP blocking requires confidence of at least 0.90")

            evidence_set = set(evidence_ids)
            matching_cluster = any(
                len(evidence_set.intersection(cluster.event_ids)) >= 2
                and evidence_set.issubset(set(cluster.event_ids))
                for cluster in correlation.clusters
            )
            if not matching_cluster:
                return DefensePolicyDecision(
                    False,
                    "IP blocking evidence must belong to one correlated incident",
                )

        try:
            action_proposal = ActionProposal(
                source_analysis_id=request.request_id,
                action_type=action_type,
                target_ip=proposal.target_ip,
                ttl_seconds=proposal.ttl_seconds,
                evidence_event_ids=evidence_ids,
                approval_status=ApprovalStatus.PENDING,
                requires_human_approval=True,
            )
        except (TypeError, ValueError) as exc:
            return DefensePolicyDecision(
                False,
                f"action proposal violates server constraints: {exc}",
            )

        return DefensePolicyDecision(
            True,
            "action proposal passed server policy",
            action_proposal,
        )
PY

cat > "$ROOT/tests/test_defense_policy_agent.py" <<'PY'
import unittest
from datetime import datetime, timezone
from uuid import uuid4

from pydantic import ValidationError

from app.agents.defense_policy import DefensePolicyAgent
from app.agents.incident_correlation import IncidentCluster, IncidentCorrelationResult
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent


class TestDefensePolicyAgent(unittest.TestCase):
    def setUp(self):
        self.agent = DefensePolicyAgent()
        self.events = [
            SecurityEvent(
                event_id=uuid4(),
                source="wazuh",
                observed_at=datetime(2026, 11, 24, 5, 0, tzinfo=timezone.utc),
                severity="high",
                agent_id="agent-1",
                event_category="authentication",
                event_summary=f"Failed login {i}",
            )
            for i in range(2)
        ]
        self.request = AIAnalysisRequest(events=self.events)
        self.ids = [event.event_id for event in self.events]
        self.cluster = IncidentCluster(
            agent_id="agent-1",
            event_category="authentication",
            event_ids=tuple(self.ids),
            started_at=self.events[0].observed_at,
            ended_at=self.events[1].observed_at,
        )
        self.correlation = IncidentCorrelationResult(
            clusters=(self.cluster,),
            uncorrelated_event_ids=(),
        )

    def proposal(self, action=RecommendedAction.NOTIFY, **overrides):
        values = {
            "summary": "Suspicious activity detected",
            "severity": "high",
            "confidence": 0.95,
            "evidence_event_ids": self.ids,
            "recommended_action": action,
            "reasoning": "Two related events were observed.",
        }
        values.update(overrides)
        return AIAnalysisProposal(**values)

    def test_notify_forces_human_approval_even_if_ai_says_false(self):
        result = self.agent.evaluate(
            self.proposal(requires_human_approval=False),
            self.request,
            self.correlation,
        )
        self.assertTrue(result.allowed)
        self.assertTrue(result.action_proposal.requires_human_approval)
        self.assertEqual(result.action_proposal.approval_status.value, "pending")

    def test_collect_evidence_is_supported(self):
        result = self.agent.evaluate(
            self.proposal(RecommendedAction.COLLECT_EVIDENCE),
            self.request,
            self.correlation,
        )
        self.assertTrue(result.allowed)
        self.assertEqual(result.action_proposal.action_type.value, "collect_evidence")

    def test_no_action_does_not_create_action(self):
        result = self.agent.evaluate(
            self.proposal(RecommendedAction.NO_ACTION),
            self.request,
            self.correlation,
        )
        self.assertTrue(result.allowed)
        self.assertIsNone(result.action_proposal)

    def test_monitor_and_human_review_are_rejected(self):
        for action in (RecommendedAction.MONITOR, RecommendedAction.HUMAN_REVIEW):
            with self.subTest(action=action):
                result = self.agent.evaluate(
                    self.proposal(action), self.request, self.correlation
                )
                self.assertFalse(result.allowed)
                self.assertIsNone(result.action_proposal)

    def test_private_ip_block_is_rejected_by_schema(self):
        with self.assertRaises(ValidationError):
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                target_ip="192.168.1.10",
                ttl_seconds=300,
            )

    def test_ttl_over_900_is_rejected_by_schema(self):
        with self.assertRaises(ValidationError):
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                target_ip="8.8.8.8",
                ttl_seconds=901,
            )

    def test_duplicate_evidence_is_rejected(self):
        result = self.agent.evaluate(
            self.proposal(evidence_event_ids=[self.ids[0], self.ids[0]]),
            self.request,
            self.correlation,
        )
        self.assertFalse(result.allowed)
        self.assertIn("duplicates", result.reason)

    def test_unknown_evidence_is_rejected(self):
        result = self.agent.evaluate(
            self.proposal(evidence_event_ids=[uuid4()]),
            self.request,
            self.correlation,
        )
        self.assertFalse(result.allowed)
        self.assertIn("unknown evidence", result.reason)

    def test_evidence_missing_from_correlation_is_rejected(self):
        incomplete = IncidentCorrelationResult(
            clusters=(),
            uncorrelated_event_ids=(self.ids[0],),
        )
        result = self.agent.evaluate(
            self.proposal(), self.request, incomplete
        )
        self.assertFalse(result.allowed)
        self.assertIn("absent from correlation", result.reason)

    def test_block_requires_high_or_critical_severity(self):
        result = self.agent.evaluate(
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                severity="medium",
                target_ip="8.8.8.8",
                ttl_seconds=300,
            ),
            self.request,
            self.correlation,
        )
        self.assertFalse(result.allowed)
        self.assertIn("severity", result.reason)

    def test_block_requires_minimum_confidence(self):
        result = self.agent.evaluate(
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                confidence=0.89,
                target_ip="8.8.8.8",
                ttl_seconds=300,
            ),
            self.request,
            self.correlation,
        )
        self.assertFalse(result.allowed)
        self.assertIn("confidence", result.reason)

    def test_block_requires_two_evidence_events_in_same_cluster(self):
        split = IncidentCorrelationResult(
            clusters=(
                IncidentCluster(
                    "agent-1",
                    "authentication",
                    (self.ids[0],),
                    self.events[0].observed_at,
                    self.events[0].observed_at,
                ),
            ),
            uncorrelated_event_ids=(self.ids[1],),
        )
        result = self.agent.evaluate(
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                target_ip="8.8.8.8",
                ttl_seconds=300,
            ),
            self.request,
            split,
        )
        self.assertFalse(result.allowed)
        self.assertIn("one correlated incident", result.reason)

    def test_valid_block_is_pending_and_human_approved(self):
        result = self.agent.evaluate(
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                target_ip="8.8.8.8",
                ttl_seconds=300,
                requires_human_approval=True,
            ),
            self.request,
            self.correlation,
        )
        self.assertTrue(result.allowed, result.reason)
        self.assertEqual(result.action_proposal.approval_status.value, "pending")
        self.assertTrue(result.action_proposal.requires_human_approval)

    def test_unknown_correlation_event_is_rejected(self):
        invalid = IncidentCorrelationResult(
            clusters=(),
            uncorrelated_event_ids=(uuid4(),),
        )
        result = self.agent.evaluate(
            self.proposal(), self.request, invalid
        )
        self.assertFalse(result.allowed)
        self.assertIn("correlation result contains unknown", result.reason)


if __name__ == "__main__":
    unittest.main()
PY

chown root:ai-defense "$ROOT/app/agents/defense_policy.py"
chmod 0640 "$ROOT/app/agents/defense_policy.py"
chown root:root "$ROOT/tests/test_defense_policy_agent.py"
chmod 0640 "$ROOT/tests/test_defense_policy_agent.py"

echo "===== VM230: DEFENSE POLICY AGENT TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_defense_policy_agent.py' -v

echo
echo "===== VM230: FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v

echo
echo "===== CREATED FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  "$ROOT/app/agents/defense_policy.py" \
  "$ROOT/tests/test_defense_policy_agent.py"
```

| 確認した項目 | 結果 |
|---|---|
| `DefensePolicyAgent` のテスト | 14件 合格 |
| エージェントの全テスト | 32件 合格 |
| `TEMPORARY_BLOCK_IP` の承認の状態 | `PENDING` に固定されることを確認 |
| IP の遮断の条件 | 重大度・信頼度・相関・証拠を確かめることを確認 |
| 作ったファイル | `defense_policy.py`（`root:ai-defense`・`640`）、`test_defense_policy_agent.py`（`root:root`・`640`） |
| 既存の API・DB、サービスの再起動 | 変更なし・再起動なし |

# おわりに

第71部で、イベントの相関・分析の統括・防御の判断のエージェントを作りました。

| エージェント | ファイル | テスト |
|---|---|---|
| `LogAnalysisAgent` | `app/agents/log_analysis.py` | 2件 合格 |
| `ThreatAnalysisAgent` | `app/agents/threat_analysis.py` | 5件 合格 |
| `IncidentCorrelationAgent` | `app/agents/incident_correlation.py` | 7件 合格 |
| `SecurityAnalysisOrchestrator` | `app/agents/security_analysis_orchestrator.py` | 4件 合格 |
| `DefensePolicyAgent` | `app/agents/defense_policy.py` | 14件 合格 |

5つのエージェントのテストは、合わせて32件すべて合格です。どのエージェントも、まだ API にはつないでおらず、防御の操作は実行しません。

次の第72部では、分析の統括のエージェントに防御の判断を組み込み、API から使えるようにします。
