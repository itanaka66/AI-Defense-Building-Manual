---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第99部　シャドウの環境で実際の LLM を通す"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第99部です。第98部では、シャドウの環境（`127.0.0.1:8001`）で、LLM の分析をテスト用の決まった応答に置き換えて、5番目のエージェントのレポートを確かめました。ここでは次のことを行います。

1. レポートの言語（`requested_language`）まで含めて、正常の流れを確かめ直す
2. 5番目のエージェントが、矛盾した入力を拒否することを確かめる（異常系8件）
3. 実際の Ollama（`qwen3:8b`）を使って、分析からレポートまでを通す
4. 通知の提案が、人の承認待ちになることを確かめる
5. 本番と同じ防御のポリシー・承認・実行ゲートウェイのテストを、シャドウの環境で実行する

本番のプロセス・本番の DB には触れません。どのテストも、DB への保存・防御の操作・通知の送信は止めて行います。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root。シャドウの領域 `/var/tmp/ai-defense-manager-shadow` は root でしか入れないので、`aidefense` のユーザーでは実行しません）

# 第1章　5番目のエージェントを確かめ直す

## 1.1　正常の流れとレポートの言語

レポートの言語の項目名は `language` ではなく `requested_language` です。シャドウのソースを直接読み込み、LLM の分析だけを決まった応答に置き換えて、HTTP のレスポンスまで確かめます。

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" \
  SHADOW="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
import importlib
import os
import pathlib
from datetime import datetime, timedelta, timezone
from unittest.mock import AsyncMock, patch
from uuid import uuid4

import httpx

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)

main_module = importlib.import_module("app.main")
assert pathlib.Path(main_module.__file__).resolve().is_relative_to(shadow)

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent

ids = [uuid4(), uuid4()]
now = datetime.now(timezone.utc)

request = AIAnalysisRequest(
    requested_language="ja",
    events=[
        SecurityEvent(
            event_id=ids[0], source="internal",
            observed_at=now, severity="high",
            agent_id="shadow-language-check",
            event_category="authentication",
            event_summary="language field test 1",
        ),
        SecurityEvent(
            event_id=ids[1], source="internal",
            observed_at=now + timedelta(seconds=30), severity="high",
            agent_id="shadow-language-check",
            event_category="authentication",
            event_summary="language field test 2",
        ),
    ],
)

proposal = AIAnalysisProposal(
    summary="言語フィールド確認",
    severity="high",
    confidence=0.95,
    evidence_event_ids=ids,
    recommended_action=RecommendedAction.NOTIFY,
    reasoning="言語フィールドの統合テスト",
)

async def main():
    ai_stub = AsyncMock(return_value=proposal)

    with (
        patch("app.agents.log_analysis.analyze_events", new=ai_stub),
        patch("app.api.analysis.save_analysis") as save_mock,
        patch("app.core.api_auth.verify_token", return_value=True),
    ):
        transport = httpx.ASGITransport(app=main_module.app)
        async with httpx.AsyncClient(
            transport=transport, base_url="http://shadow-test"
        ) as client:
            response = await client.post(
                "/api/v1/analysis",
                headers={"Authorization": "Bearer shadow-test-only"},
                json=request.model_dump(mode="json"),
            )

    assert response.status_code == 200, response.text

    report = response.json()["report"]
    print("HTTP_STATUS:", response.status_code)
    print("REPORT_REQUESTED_LANGUAGE:", report.get("requested_language"))
    print("REPORT_LANGUAGE_FIELD_EXISTS:", "requested_language" in report)
    print("AI_STUB_CALL_COUNT:", ai_stub.call_count)
    print("SAVE_INTERCEPTED_CALL_COUNT:", save_mock.call_count)

    assert report["requested_language"] == "ja"
    assert ai_stub.call_count == 1
    assert save_mock.call_count == 1

    print("REPORT_LANGUAGE_FIELD_TEST: PASS")
    print("DATABASE_PERSISTENCE_SUPPRESSED: PASS")

asyncio.run(main())
PY
```

| 確かめた項目 | 結果 |
|---|---|
| レポートの作成・日本語のサマリー | PASS（文字の欠けなし） |
| `requested_language` | `ja` |
| イベント数・証拠の ID・相関・ポリシーの判定 | PASS |
| DB への保存 | 止めた |

第98部の「日本語の文字の欠け」は、このテストで欠けていないことを確かめられました。

## 1.2　異常系

相関の結果やポリシーの判定と矛盾する入力を渡し、レポートの作成を拒否するかを確かめます。

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" \
  SHADOW="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import importlib
import os
import pathlib
from dataclasses import replace
from datetime import datetime, timezone
from uuid import uuid4

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)

main_module = importlib.import_module("app.main")
assert pathlib.Path(main_module.__file__).resolve().is_relative_to(shadow)

from app.agents.defense_policy import DefensePolicyDecision
from app.agents.incident_correlation import (
    IncidentCluster,
    IncidentCorrelationResult,
)
from app.agents.security_report import SecurityReportAgent, SecurityReportError
from app.schemas.action import ActionProposal, ActionType
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent

event_id = uuid4()
event = SecurityEvent(
    event_id=event_id,
    source="internal",
    observed_at=datetime.now(timezone.utc),
    severity="high",
    event_category="authentication",
    event_summary="shadow negative test",
)
request = AIAnalysisRequest(events=[event], requested_language="ja")
proposal = AIAnalysisProposal(
    summary="異常系テスト",
    severity="high",
    confidence=0.95,
    evidence_event_ids=[event_id],
    recommended_action=RecommendedAction.NO_ACTION,
    reasoning="異常系テスト",
)
correlation = IncidentCorrelationResult(
    clusters=(),
    uncorrelated_event_ids=(event_id,),
)
policy = DefensePolicyDecision(
    allowed=True,
    reason="no action required",
    action_proposal=None,
)
agent = SecurityReportAgent()

def must_reject(name, req=request, prop=proposal, corr=correlation, pol=policy):
    try:
        agent.generate(req, prop, corr, pol)
    except SecurityReportError:
        print(name + ": PASS")
        return
    raise AssertionError(name + ": expected SecurityReportError")

# 1. Duplicate event IDs inside correlation clusters.
cluster_duplicate = IncidentCluster(
    agent_id="agent-x",
    event_category="authentication",
    event_ids=(event_id, event_id),
    started_at=event.observed_at,
    ended_at=event.observed_at,
)
must_reject(
    "DUPLICATE_CORRELATED_EVENT_IDS",
    corr=IncidentCorrelationResult(
        clusters=(cluster_duplicate,),
        uncorrelated_event_ids=(),
    ),
)

# 2. Unknown event ID in correlation.
unknown_id = uuid4()
cluster_unknown = replace(cluster_duplicate, event_ids=(unknown_id,))
must_reject(
    "UNKNOWN_CORRELATED_EVENT_ID",
    corr=IncidentCorrelationResult(
        clusters=(cluster_unknown,),
        uncorrelated_event_ids=(),
    ),
)

# 3. Incomplete correlation coverage.
must_reject(
    "INCOMPLETE_CORRELATION_COVERAGE",
    corr=IncidentCorrelationResult(clusters=(), uncorrelated_event_ids=()),
)

# 4. Duplicate uncorrelated event IDs.
must_reject(
    "DUPLICATE_UNCORRELATED_EVENT_IDS",
    corr=IncidentCorrelationResult(
        clusters=(),
        uncorrelated_event_ids=(event_id, event_id),
    ),
)

# 5. Duplicate event IDs in request.
must_reject(
    "DUPLICATE_REQUEST_EVENT_IDS",
    req=request.model_copy(update={"events": [event, event]}),
)

# 6. Duplicate evidence IDs.
must_reject(
    "DUPLICATE_EVIDENCE_EVENT_IDS",
    prop=proposal.model_copy(
        update={"evidence_event_ids": [event_id, event_id]}
    ),
)

# 7. Allowed non-NO_ACTION proposal without server action proposal.
notify = proposal.model_copy(
    update={"recommended_action": RecommendedAction.NOTIFY}
)
must_reject(
    "ALLOWED_ACTION_WITHOUT_POLICY_PROPOSAL",
    prop=notify,
)

# 8. Rejected policy decision containing an action proposal.
action = ActionProposal(
    source_analysis_id=request.request_id,
    action_type=ActionType.NOTIFY,
    evidence_event_ids=[event_id],
)
must_reject(
    "REJECTED_POLICY_WITH_ACTION_PROPOSAL",
    pol=DefensePolicyDecision(
        allowed=False,
        reason="rejected for negative test",
        action_proposal=action,
    ),
)

print("NEGATIVE_CASES: 8")
print("SECURITY_REPORT_NEGATIVE_TESTS: PASS")
PY
```

| テスト | 結果 |
|---|---|
| 相関のイベントの ID の重複 | PASS |
| 未知の相関のイベントの ID | PASS |
| 相関の対象のイベントの欠け | PASS |
| 相関しなかったイベントの ID の重複 | PASS |
| リクエストのイベントの ID の重複 | PASS |
| 証拠のイベントの ID の重複 | PASS |
| 許可の判定と操作の提案の矛盾 | PASS |
| 拒否の判定と操作の提案の矛盾 | PASS |

# 第2章　実際の LLM を通す

## 2.1　つなぐ先とモデル

シャドウの API は Ollama の接続先を `127.0.0.1:1`（つながらない先）にして起動していますが、単独の Python から設定を読むと、本物の Ollama（`192.168.0.180:11434`）が設定されています。分析のサービスが使うモデルは `qwen3:8b` です。

> **実行先：VM 230**

```bash
set -e

echo "===== SHADOW CONFIG ENV PREFIX ====="
sed -n '1,100p' /opt/ai-defense-manager/app/core/config.py

echo
echo "===== OLLAMA AVAILABLE MODELS ====="
curl -fsS --max-time 5 \
  http://192.168.0.180:11434/api/tags |
  /opt/ai-defense-manager/venv/bin/python -c '
import json,sys
data=json.load(sys.stdin)
for model in data.get("models", []):
    print(model.get("name", "unknown"))
'

echo
echo "===== SHADOW UVICORN PROCESS ENV (SAFE FIELDS) ====="
PID_FILE=/var/tmp/ai-defense-manager-shadow/data/uvicorn.pid
if [ -r "$PID_FILE" ]; then
  PID=$(cat "$PID_FILE")
  tr '\0' '\n' < "/proc/$PID/environ" |
    grep -E '^(AIDM_OLLAMA_BASE_URL|AIDM_ANALYSIS_TIMEOUT_SECONDS)=' ||
    true
fi
```

Ollama に `qwen3:8b` があり、シャドウの API は引き続き `127.0.0.1:1` を見ていることを確かめました。

## 2.2　LLM の分析だけを試す

合成のイベント1件（`source="internal"`）を、シャドウのソースから `analyze_events()` に直接渡します。API は通さず、DB にも保存しません。

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  SHADOW="$SHADOW" \
  PYTHONPATH="$SHADOW" \
  AIDM_OLLAMA_BASE_URL="http://192.168.0.180:11434/" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
import os
import pathlib
import sys
from datetime import datetime, timezone

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)
sys.path.insert(0, str(shadow))

from app.services.analysis_history import DB_PATH
assert pathlib.Path(DB_PATH).resolve() == (
    shadow / "data" / "ai-defense-shadow.db"
).resolve(), f"Unexpected DB path: {DB_PATH}"

from app.services.ai_analysis import analyze_events, MODEL_NAME
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.security_event import SecurityEvent

assert MODEL_NAME == "qwen3:8b"

event = SecurityEvent(
    source="internal",
    observed_at=datetime.now(timezone.utc),
    severity="high",
    rule_id="SHADOW-LLM-TEST",
    agent_id="shadow-test-agent",
    agent_name="shadow-test",
    event_category="authentication",
    event_summary=(
        "Synthetic test event: multiple failed authentication attempts "
        "were observed in an isolated test scenario."
    ),
)

request = AIAnalysisRequest(
    events=[event],
    requested_language="ja",
)

print("SHADOW_SOURCE:", pathlib.Path(
    sys.modules["app.services.ai_analysis"].__file__
).resolve())
print("SHADOW_DB:", DB_PATH)
print("MODEL:", MODEL_NAME)
print("EVENT_COUNT:", len(request.events))
print("LLM_REQUEST: START")

try:
    proposal = asyncio.run(analyze_events(request))
    assert set(proposal.evidence_event_ids).issubset({event.event_id})

    print("LLM_REQUEST: PASS")
    print("PROPOSAL_SCHEMA: PASS")
    print("EVIDENCE_IDS_VALID: PASS")
    print("SEVERITY:", proposal.severity)
    print("CONFIDENCE:", proposal.confidence)
    print("RECOMMENDED_ACTION:", proposal.recommended_action.value)
    print("HUMAN_APPROVAL_REQUIRED:", proposal.requires_human_approval)
    print("SUMMARY:", proposal.summary[:500])
    print("REASONING:", proposal.reasoning[:500])
except Exception as exc:
    print("LLM_REQUEST: FAIL")
    print("ERROR_TYPE:", type(exc).__name__)
    print("ERROR:", str(exc)[:500])
    raise
PY
```

`qwen3:8b` の推論は成功し、スキーマの検証・入力のイベントの ID との照合にも通りました（信頼度 0.85、推奨は `no_action`）。

## 2.3　分析からレポートまでを通す

オーケストレーターの処理は、相関 → 実際の LLM による脅威の分析 → サーバーの側のポリシーの判定 → 5番目のエージェントのレポート、の順です。DB への保存・防御の操作・通知は止めて、全体を通します。

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  SHADOW="$SHADOW" \
  PYTHONPATH="$SHADOW" \
  AIDM_OLLAMA_BASE_URL="http://192.168.0.180:11434/" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
import os
import pathlib
import sys
from datetime import datetime, timedelta, timezone
from uuid import uuid4

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)
sys.path.insert(0, str(shadow))

from app.services.analysis_history import DB_PATH
expected_db = shadow / "data" / "ai-defense-shadow.db"
assert pathlib.Path(DB_PATH).resolve() == expected_db.resolve()

from app.agents.security_analysis_orchestrator import SecurityAnalysisOrchestrator
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.security_event import SecurityEvent

now = datetime.now(timezone.utc)
events = [
    SecurityEvent(
        event_id=uuid4(),
        source="internal",
        observed_at=now,
        severity="high",
        rule_id="SHADOW-INTEGRATION-001",
        agent_id="shadow-integration-agent",
        agent_name="shadow-integration",
        event_category="authentication",
        event_summary=(
            "Synthetic event 1: repeated failed authentication attempts "
            "from a test account."
        ),
    ),
    SecurityEvent(
        event_id=uuid4(),
        source="internal",
        observed_at=now + timedelta(seconds=30),
        severity="high",
        rule_id="SHADOW-INTEGRATION-002",
        agent_id="shadow-integration-agent",
        agent_name="shadow-integration",
        event_category="authentication",
        event_summary=(
            "Synthetic event 2: another failed authentication attempt "
            "in the same isolated test scenario."
        ),
    ),
]

request = AIAnalysisRequest(events=events, requested_language="ja")

async def main():
    result = await SecurityAnalysisOrchestrator().analyze(request)

    assert result.report is not None
    assert set(result.proposal.evidence_event_ids).issubset(
        {event.event_id for event in events}
    )
    assert result.report.event_count == len(events)

    print("ORCHESTRATOR: PASS")
    print("CORRELATION_CLUSTER_COUNT:", len(result.correlation.clusters))
    print("CORRELATED_EVENT_COUNT:", sum(
        len(cluster.event_ids) for cluster in result.correlation.clusters
    ))
    print("UNCORRELATED_EVENT_COUNT:", len(
        result.correlation.uncorrelated_event_ids
    ))
    print("PROPOSAL_SEVERITY:", result.proposal.severity)
    print("PROPOSAL_CONFIDENCE:", result.proposal.confidence)
    print("PROPOSAL_ACTION:", result.proposal.recommended_action.value)
    print("EVIDENCE_ID_COUNT:", len(result.proposal.evidence_event_ids))
    print("POLICY_ALLOWED:", result.policy_decision.allowed)
    print("POLICY_REASON:", result.policy_decision.reason)
    print("ACTION_PROPOSAL_CREATED:", (
        result.policy_decision.action_proposal is not None
    ))
    if result.policy_decision.action_proposal is not None:
        print("ACTION_APPROVAL_STATUS:",
              result.policy_decision.action_proposal.approval_status.value)
        print("ACTION_REQUIRES_HUMAN_APPROVAL:",
              result.policy_decision.action_proposal.requires_human_approval)
    print("REPORT_LANGUAGE:", result.report.requested_language)
    print("REPORT_SEVERITY:", result.report.severity)
    print("REPORT_EVENT_COUNT:", result.report.event_count)
    print("REPORT_SUMMARY:", result.report.summary[:500])
    print("DATABASE_WRITE: NOT INVOKED")
    print("ACTION_EXECUTION: NOT INVOKED")
    print("NOTIFICATION: NOT INVOKED")

asyncio.run(main())
PY
```

| 確かめた項目 | 結果 |
|---|---|
| Ollama の推論 | PASS |
| 相関 | PASS（2件を1つのまとまりに） |
| 脅威の分析・証拠の ID（2件） | PASS |
| ポリシーの判定 | 許可（操作の提案なし） |
| レポート（日本語） | PASS |
| DB への書き込み・防御の操作・通知 | どれも起きていない |

LLM は重大度の高いイベント2件を見つけましたが、信頼度 0.85 で `no_action` を選びました。LLM がイベントを見つけただけでは、防御の操作に進まないことが分かります。

## 2.4　通知の提案

LLM の判断の揺れに左右されないよう、決まった `notify`（通知）の提案を使って、ポリシーの判定からレポートまでを確かめます。

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  SHADOW="$SHADOW" \
  PYTHONPATH="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import pathlib
import sys
from datetime import datetime, timedelta, timezone
from uuid import uuid4

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)
sys.path.insert(0, str(shadow))

from app.services.analysis_history import DB_PATH
assert pathlib.Path(DB_PATH).resolve() == (
    shadow / "data" / "ai-defense-shadow.db"
).resolve()

from app.agents.defense_policy import DefensePolicyAgent
from app.agents.incident_correlation import IncidentCorrelationAgent
from app.agents.security_report import SecurityReportAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal
from app.schemas.security_event import SecurityEvent
from app.schemas.action import ApprovalStatus, ActionType

now = datetime.now(timezone.utc)
events = [
    SecurityEvent(
        event_id=uuid4(),
        source="internal",
        observed_at=now,
        severity="high",
        agent_id="shadow-notify-agent",
        agent_name="shadow-notify",
        event_category="authentication",
        event_summary="Synthetic repeated authentication failure event A.",
    ),
    SecurityEvent(
        event_id=uuid4(),
        source="internal",
        observed_at=now + timedelta(seconds=20),
        severity="high",
        agent_id="shadow-notify-agent",
        agent_name="shadow-notify",
        event_category="authentication",
        event_summary="Synthetic repeated authentication failure event B.",
    ),
]

request = AIAnalysisRequest(events=events, requested_language="ja")
proposal = AIAnalysisProposal(
    summary="合成認証イベントに対する通知提案",
    severity="high",
    confidence=0.95,
    evidence_event_ids=[event.event_id for event in events],
    recommended_action="notify",
    requires_human_approval=True,
    reasoning="シャドウ環境の通知ポリシー検証用提案。",
)

correlation = IncidentCorrelationAgent().analyze(request)
decision = DefensePolicyAgent().evaluate(
    proposal, request, correlation
)

assert decision.allowed is True, decision.reason
assert decision.action_proposal is not None
action = decision.action_proposal
assert action.action_type == ActionType.NOTIFY
assert action.approval_status == ApprovalStatus.PENDING
assert action.requires_human_approval is True

report = SecurityReportAgent().generate(
    request, proposal, correlation, decision
)
assert report is not None

print("POLICY_ALLOWED:", decision.allowed)
print("POLICY_REASON:", decision.reason)
print("ACTION_PROPOSAL_CREATED:", decision.action_proposal is not None)
print("ACTION_TYPE:", action.action_type.value)
print("APPROVAL_STATUS:", action.approval_status.value)
print("HUMAN_APPROVAL_REQUIRED:", action.requires_human_approval)
print("REPORT_GENERATED:", report is not None)
print("REPORT_LANGUAGE:", report.requested_language)
print("REPORT_EVENT_COUNT:", report.event_count)
print("NOTIFICATION_SENT: NO")
print("ACTION_EXECUTED: NO")
print("DATABASE_WRITE: NO")
print("SHADOW_NOTIFY_POLICY_TEST: PASS")
PY
```

| 項目 | 結果 |
|---|---|
| ポリシーの判定 | 許可 |
| 操作の提案 | `notify`、承認の状態は `pending` |
| 人の承認 | 必要 |
| 通知の送信・操作の実行・DB への書き込み | なし |

AI が通知を提案しても、人の承認を経ずに送られないことを確かめました。

# 第3章　本番と同じテストをシャドウで実行する

## 3.1　防御のポリシー

シャドウの環境には、テストのファイルを写していませんでした。本番のテストのファイルを、内容を変えずにシャドウに写します。

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

install -d -o root -g ai-defense -m 0750 "$SHADOW/tests"

install -o root -g ai-defense -m 0640 \
  /opt/ai-defense-manager/tests/test_defense_policy_agent.py \
  "$SHADOW/tests/test_defense_policy_agent.py"

echo "===== SHADOW TEST FILE ====="
ls -l "$SHADOW/tests/test_defense_policy_agent.py"

echo
echo "===== SOURCE FILE HASH COMPARISON ====="
sha256sum \
  /opt/ai-defense-manager/tests/test_defense_policy_agent.py \
  "$SHADOW/tests/test_defense_policy_agent.py"
```

`unittest` がテストのディレクトリを読み込めるよう、空の `__init__.py` を置いて実行します。

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

install -o root -g ai-defense -m 0640 /dev/null \
  "$SHADOW/tests/__init__.py"

runuser -u ai-defense -- env \
  SHADOW="$SHADOW" \
  PYTHONPATH="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import pathlib
import sys
import unittest

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)
sys.path.insert(0, str(shadow))

from app.services.analysis_history import DB_PATH

assert pathlib.Path(DB_PATH).resolve() == (
    shadow / "data" / "ai-defense-shadow.db"
).resolve()

suite = unittest.defaultTestLoader.discover(
    start_dir=str(shadow / "tests"),
    pattern="test_defense_policy_agent.py",
    top_level_dir=str(shadow),
)

result = unittest.TextTestRunner(verbosity=2).run(suite)

print("SHADOW_DB:", pathlib.Path(DB_PATH).resolve())
print("TESTS_RUN:", result.testsRun)
print("FAILURES:", len(result.failures))
print("ERRORS:", len(result.errors))
print("DEFENSE_POLICY_TESTS:", "PASS" if result.wasSuccessful() else "FAIL")

sys.exit(0 if result.wasSuccessful() else 1)
PY
```

防御のポリシーのテスト17件がすべて成功しました（プライベートの IP の拒否、信頼度 0.90 未満の拒否、証拠と IP が合わないときの拒否など）。

## 3.2　承認と実行ゲートウェイ

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

install -d -o root -g ai-defense -m 0750 "$SHADOW/tests"

for file in \
  test_approval_integration.py \
  test_execution_gateway.py
do
  install -o root -g ai-defense -m 0640 \
    "/opt/ai-defense-manager/tests/$file" \
    "$SHADOW/tests/$file"
done

echo "===== TEST FILE HASHES ====="
sha256sum \
  /opt/ai-defense-manager/tests/test_approval_integration.py \
  "$SHADOW/tests/test_approval_integration.py" \
  /opt/ai-defense-manager/tests/test_execution_gateway.py \
  "$SHADOW/tests/test_execution_gateway.py"

echo
echo "===== SHADOW APPROVAL AND EXECUTION TESTS ====="
runuser -u ai-defense -- env \
  SHADOW="$SHADOW" \
  PYTHONPATH="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import pathlib
import sys
import unittest

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)
sys.path.insert(0, str(shadow))

from app.services.analysis_history import DB_PATH

assert pathlib.Path(DB_PATH).resolve() == (
    shadow / "data" / "ai-defense-shadow.db"
).resolve()

loader = unittest.defaultTestLoader
suite = unittest.TestSuite()

for name in (
    "tests.test_approval_integration",
    "tests.test_execution_gateway",
):
    suite.addTests(loader.loadTestsFromName(name))

result = unittest.TextTestRunner(verbosity=2).run(suite)

print("SHADOW_DB:", pathlib.Path(DB_PATH).resolve())
print("TESTS_RUN:", result.testsRun)
print("FAILURES:", len(result.failures))
print("ERRORS:", len(result.errors))
print("APPROVAL_EXECUTION_TESTS:",
      "PASS" if result.wasSuccessful() else "FAIL")

sys.exit(0 if result.wasSuccessful() else 1)
PY
```

承認の API の結合のテスト5件と、実行ゲートウェイ（状態の移り・DB・取り消し・復旧・時間切れ）のテスト60件、計65件がすべて成功しました。

# おわりに

第99部で、シャドウの環境で実際の LLM を通し、本番と同じテストを実行しました。

| 項目 | 結果 |
|---|---|
| 5番目のエージェント | 正常の流れ・`requested_language`・異常系8件 PASS |
| 実際の LLM（`qwen3:8b`） | 分析からレポートまで PASS。イベントを見つけても `no_action` なら操作の提案は無い |
| 通知の提案 | 許可されても承認待ち（`pending`） |
| 本番と同じテスト | 防御のポリシー17件、承認・実行ゲートウェイ65件 PASS |
| 本番 | 変えていない |

次の第100部では、副作用の無い模擬の実行アダプターを作り、承認から実行・取り消し・時間切れ・復旧までの流れをシャドウの DB で確かめます。
