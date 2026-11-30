---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第94部　5番目のエージェント SecurityReportAgent"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第94部です。第93部で、DB の日次のバックアップを作りました。ここでは、当初の計画の5つのエージェントのうち、最後に残った5番目の「セキュリティのレポートを作るエージェント」（SecurityReportAgent）を作ります。

| エージェント | 状態 |
|---|---|
| LogAnalysisAgent（ログの分析） | 作成済み |
| ThreatAnalysisAgent（脅威の分析） | 作成済み |
| IncidentCorrelationAgent（インシデントの相関の分析） | 作成済み |
| DefensePolicyAgent（防御策の提案の判定） | 作成済み |
| SecurityReportAgent（セキュリティのレポート） | この部で作る |

SecurityReportAgent は、**LLM を新たに呼ばない、決まった手順でレポートを組み立てるエージェント**にします。AI の解釈し直しで重大度やポリシーの判定が変わるのを防ぎ、ほかの4つのエージェントの確定した結果だけをレポートにするためです。

- 4つのエージェントの結果をまとめる（重大度・信頼度・証拠のイベント・相関したインシデント）
- 防御のポリシーの判定の結果を書き、分析の結果とサーバーの側の判定を分けて示す
- 確かめていないことと、分析の制約を書く
- JSON の機械で読める形にし、日本語・英語の両方に対応する
- IP アドレス・メールアドレス・認証情報などは、既存のサニタイザーで処理する
- 防御の操作や承認の状態の変更は一切しない

この部では、動いているサービス（`ai-defense-manager.service`）は再起動せず、DB の表も足しません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　今の作りを確かめる

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== PROJECT STRUCTURE ====="
find app tests -maxdepth 3 -type f \
  \( -name '*.py' -o -name '*.sql' \) 2>/dev/null | sort

echo
echo "===== AGENT RELATED FILES ====="
find app -type f -name '*.py' \
  | grep -Ei 'agent|analysis|report|incident|threat|policy' \
  | sort

echo
echo "===== EXISTING AGENT CLASSES ====="
grep -RInE 'class .*Agent|class .*Report|SecurityReport|report_generator' \
  app tests --include='*.py' 2>/dev/null | head -100

echo
echo "===== API ROUTES ====="
grep -RInE '@router\\.(get|post|put)|@app\\.(get|post|put)' \
  app/api app --include='*.py' 2>/dev/null | head -100

echo
echo "===== REPORT RELATED TESTS ====="
find tests -type f -name 'test_*.py' 2>/dev/null \
  | grep -Ei 'agent|report|analysis|incident|threat' \
  | sort

echo
echo "===== SERVICE STATE (NO RESTART) ====="
systemctl is-active ai-defense-manager.service
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SECURITY ANALYSIS ORCHESTRATOR ====="
sed -n '1,280p' app/agents/security_analysis_orchestrator.py

echo
echo "===== ANALYSIS SCHEMAS ====="
sed -n '1,260p' app/schemas/security_analysis_response.py
sed -n '1,240p' app/schemas/analysis.py

echo
echo "===== ANALYSIS PROPOSAL SCHEMA ====="
sed -n '1,240p' app/schemas/analysis_proposal.py

echo
echo "===== ANALYSIS API ====="
sed -n '1,300p' app/api/analysis.py

echo
echo "===== ANALYSIS HISTORY SERVICE ====="
sed -n '1,280p' app/services/analysis_history.py

echo
echo "===== EXISTING AGENT INTERFACES ====="
for f in app/agents/log_analysis.py app/agents/threat_analysis.py \
         app/agents/incident_correlation.py app/agents/defense_policy.py; do
  echo "--- $f"
  sed -n '1,220p' "$f"
done

echo
echo "===== MAIN ROUTER REGISTRATION ====="
sed -n '1,260p' app/main.py
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== ORCHESTRATOR ====="
sed -n '1,300p' app/agents/security_analysis_orchestrator.py

echo
echo "===== SECURITY RESPONSE SCHEMA ====="
sed -n '1,300p' app/schemas/security_analysis_response.py

echo
echo "===== ANALYSIS REQUEST SCHEMA ====="
sed -n '1,260p' app/schemas/analysis.py

echo
echo "===== PROPOSAL SCHEMA ====="
sed -n '1,260p' app/schemas/analysis_proposal.py

echo
echo "===== EVENT SANITIZER ====="
sed -n '1,240p' app/services/event_sanitizer.py

echo
echo "===== ORCHESTRATOR TESTS ====="
sed -n '1,300p' tests/test_security_analysis_orchestrator.py

echo
echo "===== RESPONSE/API TESTS ====="
sed -n '1,260p' tests/test_security_analysis_api.py
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== WAZUH API RESPONSE CONTRACT ====="
sed -n '1,300p' app/api/wazuh.py

echo
echo "===== WAZUH SCHEMAS ====="
sed -n '1,260p' app/schemas/wazuh.py

echo
echo "===== SECURITY EVENT SCHEMA ====="
sed -n '1,260p' app/schemas/security_event.py

echo
echo "===== RESPONSE MODEL REFERENCES ====="
grep -RIn "SecurityAnalysisResponse\\|SecurityAnalysisResult" \
  app tests --include='*.py' 2>/dev/null

echo
echo "===== GIT WORKTREE ====="
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git status --short
else
  echo "GIT_WORKTREE_NOT_AVAILABLE"
fi
```

Wazuh の分析の API も、`/api/v1/analysis` と同じ `SecurityAnalysisResponse` を使い、同じオーケストレーターを通ります。オーケストレーターの結果と共通のレスポンスにレポートを足せば、両方の API に反映されます。承認の API や実行のゲートウェイにはつなぎません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== WAZUH EDGE TESTS ====="
sed -n '1,320p' tests/test_wazuh_api_edges.py

echo
echo "===== RESPONSE CONSTRUCTION TESTS ====="
grep -RIn "from_result\\|SecurityAnalysisResult(" tests --include='*.py'

echo
echo "===== SANITIZER TESTS ====="
grep -RIn "sanitize_analysis_text" tests --include='*.py'

echo
echo "===== TEST CONFIGURATION ====="
ls -l pyproject.toml pytest.ini setup.cfg tox.ini 2>/dev/null
```

既存のテストは `SecurityAnalysisResult` をじかに作っているので、レポートの項目を必須にすると互換が壊れます。既存のテストや外からの模したものではレポートを省いてもよいことにし、実際のオーケストレーターでは必ず SecurityReportAgent がレポートを作る作りにします。

# 第2章　作る

## 2.1　エージェントと統合

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

cat > app/schemas/security_report.py <<'PY'
"""Structured security report generated from validated analysis results."""

from datetime import datetime, timezone
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field


class SecurityReport(BaseModel):
    """Machine-readable report; it never authorizes or executes an action."""

    model_config = ConfigDict(extra="forbid", frozen=True)

    report_version: str = "1.0"
    generated_at: datetime = Field(
        default_factory=lambda: datetime.now(timezone.utc)
    )
    requested_language: str = Field(pattern=r"^(ja|en)$")
    summary: str = Field(min_length=1, max_length=2000)
    reasoning: str = Field(min_length=1, max_length=4000)
    severity: str = Field(pattern=r"^(info|low|medium|high|critical)$")
    confidence: float = Field(ge=0.0, le=1.0)
    recommended_action: str
    event_count: int = Field(ge=1)
    evidence_event_ids: tuple[UUID, ...]
    correlated_event_ids: tuple[UUID, ...]
    uncorrelated_event_ids: tuple[UUID, ...]
    incident_count: int = Field(ge=0)
    policy_allowed: bool
    policy_reason: str = Field(min_length=1, max_length=1000)
    policy_action_type: str | None = None
    requires_human_approval: bool
    limitations: tuple[str, ...]
PY

cat > app/agents/security_report.py <<'PY'
"""Deterministic security report assembly from validated agent outputs."""

from app.agents.defense_policy import DefensePolicyDecision
from app.agents.incident_correlation import IncidentCorrelationResult
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_report import SecurityReport
from app.services.event_sanitizer import sanitize_analysis_text


class SecurityReportError(ValueError):
    """Raised when report inputs are internally inconsistent."""


class SecurityReportAgent:
    """Build a sanitized report without invoking an LLM or taking action."""

    @staticmethod
    def _clean(value: str, limit: int) -> str:
        return sanitize_analysis_text(value, limit)

    def generate(
        self,
        request: AIAnalysisRequest,
        proposal: AIAnalysisProposal,
        correlation: IncidentCorrelationResult,
        policy_decision: DefensePolicyDecision,
    ) -> SecurityReport:
        event_ids = {event.event_id for event in request.events}
        evidence_ids = tuple(proposal.evidence_event_ids)
        correlated_ids = tuple(
            event_id
            for cluster in correlation.clusters
            for event_id in cluster.event_ids
        )
        uncorrelated_ids = tuple(correlation.uncorrelated_event_ids)

        if len(event_ids) != len(request.events):
            raise SecurityReportError("request contains duplicate event IDs")
        if len(set(evidence_ids)) != len(evidence_ids):
            raise SecurityReportError("duplicate evidence event IDs")
        if not set(evidence_ids).issubset(event_ids):
            raise SecurityReportError("evidence references unknown events")
        if len(set(correlated_ids)) != len(correlated_ids):
            raise SecurityReportError("correlation contains duplicate event IDs")
        if not set(correlated_ids).issubset(event_ids):
            raise SecurityReportError("correlation references unknown events")
        if len(set(uncorrelated_ids)) != len(uncorrelated_ids):
            raise SecurityReportError("uncorrelated list contains duplicate IDs")
        if not set(uncorrelated_ids).issubset(event_ids):
            raise SecurityReportError("uncorrelated list references unknown events")
        if set(correlated_ids).intersection(uncorrelated_ids):
            raise SecurityReportError("correlated and uncorrelated events overlap")
        if set(correlated_ids).union(uncorrelated_ids) != event_ids:
            raise SecurityReportError("correlation does not account for every event")

        action = policy_decision.action_proposal
        if policy_decision.allowed:
            if (
                proposal.recommended_action != RecommendedAction.NO_ACTION
                and action is None
            ):
                raise SecurityReportError(
                    "allowed action is missing its server policy proposal"
                )
        elif action is not None:
            raise SecurityReportError(
                "rejected policy decision contains an action proposal"
            )

        limitations: list[str] = []
        if uncorrelated_ids:
            limitations.append(
                "相関できていないイベントがあります"
                if request.requested_language == "ja"
                else "Some events could not be correlated."
            )
        if proposal.confidence < 0.70:
            limitations.append(
                "分析信頼度が低いため、追加確認が必要です"
                if request.requested_language == "ja"
                else "Low analysis confidence requires additional review."
            )
        if not policy_decision.allowed:
            limitations.append(
                "サーバーポリシーにより提案された処置は許可されていません"
                if request.requested_language == "ja"
                else "The proposed action was rejected by server policy."
            )

        return SecurityReport(
            requested_language=request.requested_language,
            summary=self._clean(proposal.summary, 2000),
            reasoning=self._clean(proposal.reasoning, 4000),
            severity=proposal.severity,
            confidence=proposal.confidence,
            recommended_action=proposal.recommended_action.value,
            event_count=len(request.events),
            evidence_event_ids=evidence_ids,
            correlated_event_ids=correlated_ids,
            uncorrelated_event_ids=uncorrelated_ids,
            incident_count=len(correlation.clusters),
            policy_allowed=policy_decision.allowed,
            policy_reason=self._clean(policy_decision.reason, 1000),
            policy_action_type=action.action_type.value if action else None,
            requires_human_approval=(
                action.requires_human_approval if action else False
            ),
            limitations=tuple(limitations),
        )
PY

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/agents/security_analysis_orchestrator.py")
source = path.read_text()

source = source.replace(
    "from app.agents.threat_analysis import ThreatAnalysisAgent\n",
    "from app.agents.threat_analysis import ThreatAnalysisAgent\n"
    "from app.agents.security_report import SecurityReportAgent\n",
)
source = source.replace(
    "from app.schemas.analysis_proposal import AIAnalysisProposal\n",
    "from app.schemas.analysis_proposal import AIAnalysisProposal\n"
    "from app.schemas.security_report import SecurityReport\n",
)
source = source.replace(
    "    policy_decision: DefensePolicyDecision\n",
    "    policy_decision: DefensePolicyDecision\n"
    "    report: SecurityReport | None = None\n",
)
source = source.replace(
    "        defense_policy_agent: DefensePolicyAgent | None = None,\n",
    "        defense_policy_agent: DefensePolicyAgent | None = None,\n"
    "        report_agent: SecurityReportAgent | None = None,\n",
)
source = source.replace(
    "        self._defense_policy_agent = (\n"
    "            defense_policy_agent or DefensePolicyAgent()\n"
    "        )\n",
    "        self._defense_policy_agent = (\n"
    "            defense_policy_agent or DefensePolicyAgent()\n"
    "        )\n"
    "        self._report_agent = report_agent or SecurityReportAgent()\n",
)
source = source.replace(
    "        return SecurityAnalysisResult(\n"
    "            proposal=proposal,\n"
    "            correlation=correlation,\n"
    "            policy_decision=policy_decision,\n"
    "        )\n",
    "        report = self._report_agent.generate(\n"
    "            request, proposal, correlation, policy_decision\n"
    "        )\n\n"
    "        return SecurityAnalysisResult(\n"
    "            proposal=proposal,\n"
    "            correlation=correlation,\n"
    "            policy_decision=policy_decision,\n"
    "            report=report,\n"
    "        )\n",
)
if "self._report_agent.generate(" not in source:
    raise SystemExit("ERROR: orchestrator integration pattern not found")
path.write_text(source)

path = Path("app/schemas/security_analysis_response.py")
source = path.read_text()
source = source.replace(
    "from app.schemas.analysis_proposal import AIAnalysisProposal\n",
    "from app.schemas.analysis_proposal import AIAnalysisProposal\n"
    "from app.schemas.security_report import SecurityReport\n",
)
source = source.replace(
    "    policy_decision: DefensePolicyDecisionResponse\n",
    "    policy_decision: DefensePolicyDecisionResponse\n"
    "    report: SecurityReport | None = None\n",
)
source = source.replace(
    "            policy_decision=policy_decision,\n",
    "            policy_decision=policy_decision,\n"
    "            report=getattr(result, 'report', None),\n",
)
if "report=getattr(result" not in source:
    raise SystemExit("ERROR: response integration pattern not found")
path.write_text(source)

print("IMPLEMENTATION_FILES_CREATED")
print("ORCHESTRATOR_AND_RESPONSE_UPDATED")
PY

echo "===== FILES ====="
ls -l app/agents/security_report.py app/schemas/security_report.py

echo
echo "===== INTEGRATION ====="
grep -n "SecurityReport\\|report=" \
  app/agents/security_analysis_orchestrator.py \
  app/schemas/security_analysis_response.py
```

レポートのスキーマ（`app/schemas/security_report.py`）、エージェントの本体（`app/agents/security_report.py`）を作り、オーケストレーターと共通のレスポンスに組み込みました。

## 2.2　既存のテスト

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_security_analysis_orchestrator \
  tests.test_security_analysis_api \
  tests.test_wazuh_api_edges
```

既存の関係のテスト25件が合格しました。分析の API・Wazuh の API の認証、履歴の保存のエラーの処理、ポリシーの判定との互換も保たれています。

## 2.3　専用のテスト

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

cat > tests/test_security_report_agent.py <<'PY'
import unittest
from datetime import datetime, timezone
from uuid import uuid4

from app.agents.defense_policy import DefensePolicyDecision
from app.agents.incident_correlation import (
    IncidentCluster,
    IncidentCorrelationResult,
)
from app.agents.security_report import (
    SecurityReportAgent,
    SecurityReportError,
)
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.schemas.security_event import SecurityEvent


class TestSecurityReportAgent(unittest.TestCase):
    def setUp(self):
        self.event_id = uuid4()
        self.event = SecurityEvent(
            event_id=self.event_id,
            source="internal",
            observed_at=datetime.now(timezone.utc),
            severity="high",
            event_category="authentication",
            event_summary="Synthetic security report test",
        )
        self.request = AIAnalysisRequest(
            events=[self.event],
            requested_language="ja",
        )
        self.proposal = AIAnalysisProposal(
            summary="Test analysis",
            severity="high",
            confidence=0.95,
            evidence_event_ids=[self.event_id],
            recommended_action=RecommendedAction.NO_ACTION,
            reasoning="Test reasoning",
        )
        self.correlation = IncidentCorrelationResult(
            clusters=(),
            uncorrelated_event_ids=(self.event_id,),
        )
        self.policy = DefensePolicyDecision(
            allowed=True,
            reason="No action required",
            action_proposal=None,
        )
        self.agent = SecurityReportAgent()

    def generate(self):
        return self.agent.generate(
            self.request,
            self.proposal,
            self.correlation,
            self.policy,
        )

    def test_generates_japanese_report(self):
        report = self.generate()

        self.assertEqual(report.requested_language, "ja")
        self.assertEqual(report.severity, "high")
        self.assertEqual(report.event_count, 1)
        self.assertEqual(report.evidence_event_ids, (self.event_id,))
        self.assertEqual(report.uncorrelated_event_ids, (self.event_id,))
        self.assertEqual(report.incident_count, 0)
        self.assertTrue(report.policy_allowed)
        self.assertIsNone(report.policy_action_type)
        self.assertFalse(report.requires_human_approval)
        self.assertTrue(report.limitations)

    def test_generates_english_report(self):
        request = self.request.model_copy(
            update={"requested_language": "en"}
        )
        report = self.agent.generate(
            request, self.proposal, self.correlation, self.policy
        )

        self.assertEqual(report.requested_language, "en")
        self.assertIn("could not be correlated", report.limitations[0])

    def test_sanitizes_sensitive_text(self):
        proposal = self.proposal.model_copy(
            update={
                "summary": "Contact admin@example.com from 8.8.8.8",
                "reasoning": "Bearer abcdefghijklmnopqrstuvwxyz012345",
            }
        )
        report = self.agent.generate(
            self.request, proposal, self.correlation, self.policy
        )

        self.assertNotIn("admin@example.com", report.summary)
        self.assertNotIn("8.8.8.8", report.summary)
        self.assertNotIn("abcdefghijklmnopqrstuvwxyz012345", report.reasoning)
        self.assertIn("[REDACTED_EMAIL]", report.summary)
        self.assertIn("[REDACTED_IP]", report.summary)
        self.assertIn("[REDACTED_SECRET]", report.reasoning)

    def test_rejects_incomplete_correlation_coverage(self):
        correlation = IncidentCorrelationResult(
            clusters=(),
            uncorrelated_event_ids=(),
        )

        with self.assertRaises(SecurityReportError):
            self.agent.generate(
                self.request, self.proposal, correlation, self.policy
            )

    def test_rejects_unknown_evidence_event(self):
        proposal = self.proposal.model_copy(
            update={"evidence_event_ids": [uuid4()]}
        )

        with self.assertRaises(SecurityReportError):
            self.agent.generate(
                self.request, proposal, self.correlation, self.policy
            )

    def test_rejects_overlap_between_correlated_and_uncorrelated(self):
        cluster = IncidentCluster(
            agent_id="agent-1",
            event_category="authentication",
            event_ids=(self.event_id,),
            started_at=self.event.observed_at,
            ended_at=self.event.observed_at,
        )
        correlation = IncidentCorrelationResult(
            clusters=(cluster,),
            uncorrelated_event_ids=(self.event_id,),
        )

        with self.assertRaises(SecurityReportError):
            self.agent.generate(
                self.request, self.proposal, correlation, self.policy
            )

    def test_policy_rejection_is_reported_without_action(self):
        rejected = DefensePolicyDecision(
            allowed=False,
            reason="Policy rejected the proposal",
            action_proposal=None,
        )
        report = self.agent.generate(
            self.request, self.proposal, self.correlation, rejected
        )

        self.assertFalse(report.policy_allowed)
        self.assertIsNone(report.policy_action_type)
        self.assertFalse(report.requires_human_approval)
        self.assertTrue(report.limitations)

    def test_report_is_immutable(self):
        report = self.generate()

        with self.assertRaises(Exception):
            report.severity = "critical"


if __name__ == "__main__":
    unittest.main()
PY

/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_security_report_agent
```

専用のテスト8件が合格しました（日本語・英語のレポート、秘密の情報の伏せ字、相関のデータの整合の検証、ポリシーで拒否されたときの安全なレポート、レポートが変わらないこと）。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
```

全266件が合格しました。

## 2.4　Git の確認

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== GIT STATUS ====="
git status --short

echo
echo "===== DIFF CHECK ====="
git diff --check

echo
echo "===== DIFF STAT ====="
git diff --stat

echo
echo "===== NEW FILES ====="
ls -l \
  app/agents/security_report.py \
  app/schemas/security_report.py \
  tests/test_security_report_agent.py
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== PROJECT DIRECTORY ====="
pwd
ls -ld . .. /opt

echo
echo "===== GIT METADATA ====="
for d in \
  /opt/ai-defense-manager/.git \
  /opt/.git \
  /.git \
  /root/ai-defense-manager/.git
do
  if [ -e "$d" ]; then
    ls -ld "$d"
  else
    echo "NOT_FOUND: $d"
  fi
done

echo
echo "===== PROJECT TOP LEVEL ====="
ls -la | head -40

echo
echo "===== GIT CONFIG ====="
git config --global --get-regexp '^(safe|init|user)\.' 2>/dev/null || true
```

`/opt/ai-defense-manager` は Git のリポジトリではなく、親の階層にも `.git` はありませんでした。このディレクトリは、アプリケーションを動かすためのコピーとして置かれています。ここで `git init` すると、元のリポジトリと関係のない別の Git の管理を作ることになるので、行いません。

# 第3章　HTTP のレスポンスにレポートが入ることを確かめる

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== API ROUTES ====="
grep -R -n -E 'SecurityAnalysisResponse|from_result|security_analysis|wazuh.*analy' \
  app/api app/routers app 2>/dev/null | head -100

echo
echo "===== RESPONSE SCHEMA ====="
sed -n '1,180p' app/schemas/security_analysis_response.py

echo
echo "===== ORCHESTRATOR ====="
sed -n '1,150p' app/agents/security_analysis_orchestrator.py

echo
echo "===== API TEST RESPONSE ASSERTIONS ====="
grep -n -A18 -B8 -E 'success_returns|policy_json|correlation' \
  tests/test_security_analysis_api.py tests/test_wazuh_api_edges.py | head -180
```

API のレスポンスのスキーマには `report` が足されましたが、今の API のテストの模した結果にはレポートが入っていません。既存のテストの合格だけでは、HTTP のレスポンスに実際のレポートの JSON が出ることを示せません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== HTTP TEST FIXTURES ====="
sed -n '175,310p' tests/test_security_analysis_api.py

echo
echo "===== SECURITY REPORT SCHEMA ====="
sed -n '1,180p' app/schemas/security_report.py

echo
echo "===== HTTP TEST IMPORTS ====="
sed -n '1,35p' tests/test_security_analysis_api.py
```

テストの共通の結果 `make_result()` にレポートを組み込み、通常の分析の API と Wazuh の API の両方で、FastAPI の実際の JSON の変換まで確かめます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_security_analysis_api.py")
source = path.read_text()

old_import = (
    "from app.schemas.security_event import SecurityEvent\n"
)
new_import = (
    "from app.schemas.security_event import SecurityEvent\n"
    "from app.schemas.security_report import SecurityReport\n"
)

if new_import not in source:
    if old_import not in source:
        raise SystemExit("IMPORT_ANCHOR_NOT_FOUND")
    source = source.replace(old_import, new_import, 1)

old_return = """        policy_decision=SimpleNamespace(
            allowed=True,
            reason="Policy permits notification",
            action_proposal=action,
        ),
    )
"""

new_return = """        policy_decision=SimpleNamespace(
            allowed=True,
            reason="Policy permits notification",
            action_proposal=action,
        ),
        report=SecurityReport(
            requested_language="ja",
            summary="HTTP integration security report",
            reasoning="Synthetic test evidence",
            severity="high",
            confidence=0.95,
            recommended_action="notify",
            event_count=1,
            evidence_event_ids=(event_id,),
            correlated_event_ids=(),
            uncorrelated_event_ids=(event_id,),
            incident_count=0,
            policy_allowed=True,
            policy_reason="Policy permits notification",
            policy_action_type="notify",
            requires_human_approval=True,
            limitations=("Synthetic test report",),
        ),
    )
"""

if new_return not in source:
    if old_return not in source:
        raise SystemExit("RESULT_ANCHOR_NOT_FOUND")
    source = source.replace(old_return, new_return, 1)

old_analysis_assert = """        self.assertIn("policy_decision", body)
        self.assertTrue(body["policy_decision"]["allowed"])
"""
new_analysis_assert = """        self.assertIn("policy_decision", body)
        self.assertIn("report", body)
        self.assertEqual(
            body["report"]["summary"],
            "HTTP integration security report",
        )
        self.assertEqual(body["report"]["requested_language"], "ja")
        self.assertEqual(body["report"]["event_count"], 1)
        self.assertTrue(body["report"]["policy_allowed"])
        self.assertTrue(body["policy_decision"]["allowed"])
"""

if old_analysis_assert not in source:
    raise SystemExit("ANALYSIS_ASSERT_ANCHOR_NOT_FOUND")
source = source.replace(old_analysis_assert, new_analysis_assert, 1)

old_wazuh_assert = """        self.assertIn("policy_decision", body)
        self.assertTrue(body["policy_decision"]["allowed"])
"""
new_wazuh_assert = """        self.assertIn("policy_decision", body)
        self.assertIn("report", body)
        self.assertEqual(
            body["report"]["summary"],
            "HTTP integration security report",
        )
        self.assertEqual(body["report"]["requested_language"], "ja")
        self.assertEqual(body["report"]["event_count"], 1)
        self.assertTrue(body["report"]["policy_allowed"])
        self.assertTrue(body["policy_decision"]["allowed"])
"""

if old_wazuh_assert not in source:
    raise SystemExit("WAZUH_ASSERT_ANCHOR_NOT_FOUND")
source = source.replace(old_wazuh_assert, new_wazuh_assert, 1)

path.write_text(source)
print("HTTP_REPORT_ASSERTIONS_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_security_analysis_api
```

`tests.test_security_analysis_api` の9件（足した HTTP のテストを含む）が合格し、両方の API でレポートの JSON が出ることを確かめました。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
```

全266件が合格しました。

# おわりに

第94部で、5番目のエージェント SecurityReportAgent を作り、当初の5つのエージェントがコードの上でそろいました。

| 項目 | 結果 |
|---|---|
| SecurityReportAgent | LLM を呼ばない、決まった手順のレポート（日本語・英語） |
| 統合 | オーケストレーターと共通のレスポンス（分析の API・Wazuh の API） |
| テスト | 専用8件、HTTP 9件、全266件 合格 |
| 動いているサービス | まだ再起動していない（新しいコードは本番のプロセスに入っていない） |
| Git | `/opt/ai-defense-manager` は Git の管理の外 |

次の第95部では、動いている API が新しいコードを使っているかを調べ、本番に入れる前の確認を進めます。
