---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第75部　実際のイベントを AI の分析に通す"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第75部です。第74部で Wazuh Manager を起動し直し、イベントが VM 230 まで届くようになりました。ここでは、そのイベントを AI の分析に通します。

1. Wazuh の API の境目（認証・取得の失敗・イベント無し・保存の失敗）のテストを足す
2. 第73部で足した `agent_name`・IP アドレスがあると AI の分析が拒否される食い違いを直す
3. 実際の Wazuh のイベント20件を、Ollama の `qwen3:8b` で1回だけ分析する
4. IP の遮断の提案に、証拠のイベントの重大度と送信元の IP の一致の条件を足す

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root。`aidefense` でログインしたときは `sudo -i` で root になる）

> **注意：** `/opt/ai-defense-manager/tests` とソースのファイルは `aidefense` では読めません。テストは root で実行してください（権限は変えません）。

# 第1章　Wazuh の API の境目のテスト

## 1.1　今の実装とテスト

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager

echo "===== 1. WAZUH API IMPLEMENTATION ====="
nl -ba "$ROOT/app/api/wazuh.py" | sed -n '1,115p'

echo
echo "===== 2. ANALYSIS RESPONSE SCHEMA ====="
nl -ba "$ROOT/app/schemas/security_analysis_response.py" | sed -n '1,240p'

echo
echo "===== 3. API AUTHENTICATION DEPENDENCIES ====="
grep -nE 'require_scope|Depends|scope|verify_token' \
  "$ROOT/app/api/wazuh.py" \
  "$ROOT/app/core/api_auth.py" 2>/dev/null

echo
echo "===== INSPECTION COMPLETE ====="
```

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager

echo "===== 1. WAZUH REQUEST SCHEMA ====="
nl -ba "$ROOT/app/schemas/wazuh.py" | sed -n '1,200p'

echo
echo "===== 2. API AUTHENTICATION IMPLEMENTATION ====="
nl -ba "$ROOT/app/core/api_auth.py" | sed -n '1,120p'

echo
echo "===== 3. EXISTING WAZUH API TESTS ====="
find "$ROOT/tests" -maxdepth 1 -type f \
  -iname '*wazuh*' -printf '%f\n' | sort

echo
echo "===== 4. EXISTING API TEST COVERAGE ====="
grep -RniE \
  'get_wazuh_events|analyze_wazuh_events|/api/v1/wazuh|WazuhAnalysisRequest' \
  "$ROOT/tests" --include='test_*.py' || true

echo
echo "===== INSPECTION COMPLETE ====="
```

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager

echo "===== 1. EXISTING WAZUH ANALYSIS API TESTS ====="
nl -ba "$ROOT/tests/test_security_analysis_api.py" | sed -n '1,340p'

echo
echo "===== 2. EXISTING WAZUH RELAY TESTS ====="
nl -ba "$ROOT/tests/test_wazuh_relay.py" | sed -n '1,260p'

echo
echo "===== 3. TEST FILE SUMMARY ====="
grep -nE '^[[:space:]]*(async )?def test_|^[[:space:]]*class Test' \
  "$ROOT/tests/test_security_analysis_api.py" \
  "$ROOT/tests/test_wazuh_relay.py"

echo
echo "===== INSPECTION COMPLETE ====="
```

| エンドポイント | 権限 | 処理 |
|---|---|---|
| `GET /api/v1/wazuh/events` | `read` | Relay からイベントを取得 |
| `POST /api/v1/wazuh/analyze` | `analyze` | 取得 → 相関 → 脅威の分析 → 防御の判断 → 履歴の保存 |

分析そのものは既存のテストで確かめていますが、HTTP の境目（認証・取得の失敗・イベント無し・保存の失敗）と、`GET /api/v1/wazuh/events` のテストがありませんでした。

## 1.2　テストを足す

新しいテストのファイル `tests/test_wazuh_api_edges.py` を1つだけ足します。既存のソースや設定は変えず、Relay・Wazuh Manager・実際の DB にはつなぎません。

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager

cat > "$ROOT/tests/test_wazuh_api_edges.py" <<'PY'
import sqlite3
import unittest
from datetime import datetime, timezone
from types import SimpleNamespace
from unittest.mock import AsyncMock, patch
from uuid import uuid4

from fastapi.testclient import TestClient

from app.agents.incident_correlation import IncidentCorrelationResult
from app.agents.security_analysis_orchestrator import SecurityAnalysisResult
from app.schemas.action import ActionProposal, ActionType
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent
from app.services.wazuh_relay import WazuhRelayError
from app.main import app


class TestWazuhAPIEdgeCases(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        # Do not enter the TestClient context manager:
        # production lifespan and database initialization must not run.
        cls.client = TestClient(app)

    @classmethod
    def tearDownClass(cls):
        cls.client.close()

    def setUp(self):
        self.event = SecurityEvent(
            event_id=uuid4(),
            source="wazuh",
            observed_at=datetime.now(timezone.utc),
            severity="high",
            rule_id="5710",
            agent_id="001",
            agent_name="worker-01",
            event_category="authentication",
            event_summary="SSH authentication failure",
        )
        self.headers = {"Authorization": "Bearer test-token"}

    def _analysis_result(self):
        proposal = AIAnalysisProposal(
            summary="Test analysis",
            severity="high",
            confidence=0.95,
            evidence_event_ids=[self.event.event_id],
            recommended_action=RecommendedAction.NOTIFY,
            reasoning="Test reasoning",
        )
        action = ActionProposal(
            source_analysis_id=uuid4(),
            action_type=ActionType.NOTIFY,
            evidence_event_ids=[self.event.event_id],
            requires_human_approval=True,
        )
        return SecurityAnalysisResult(
            proposal=proposal,
            correlation=IncidentCorrelationResult(
                clusters=(),
                uncorrelated_event_ids=(self.event.event_id,),
            ),
            policy_decision=SimpleNamespace(
                allowed=True,
                reason="Policy permits notification",
                action_proposal=action,
            ),
        )

    def _post_analyze(self):
        return self.client.post(
            "/api/v1/wazuh/analyze",
            headers=self.headers,
            json={
                "limit": 10,
                "since_minutes": 30,
                "requested_language": "ja",
            },
        )

    def test_get_events_success(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[self.event]),
            ) as fetch,
        ):
            response = self.client.get(
                "/api/v1/wazuh/events?limit=10&since_minutes=30",
                headers=self.headers,
            )

        self.assertEqual(response.status_code, 200)
        self.assertEqual(len(response.json()), 1)
        self.assertEqual(response.json()[0]["agent_name"], "worker-01")
        fetch.assert_awaited_once_with(limit=10, since_minutes=30)

    def test_get_events_without_token_returns_401(self):
        response = self.client.get("/api/v1/wazuh/events")
        self.assertEqual(response.status_code, 401)
        self.assertIn("WWW-Authenticate", response.headers)

    def test_get_events_invalid_token_returns_401(self):
        with patch("app.core.api_auth.verify_token", return_value=False):
            response = self.client.get(
                "/api/v1/wazuh/events", headers=self.headers
            )
        self.assertEqual(response.status_code, 401)

    def test_get_events_insufficient_scope_returns_403(self):
        with patch(
            "app.core.api_auth.verify_token",
            side_effect=PermissionError("insufficient scope"),
        ):
            response = self.client.get(
                "/api/v1/wazuh/events", headers=self.headers
            )
        self.assertEqual(response.status_code, 403)

    def test_get_events_relay_error_returns_502(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(
                    side_effect=WazuhRelayError("relay unavailable")
                ),
            ),
        ):
            response = self.client.get(
                "/api/v1/wazuh/events", headers=self.headers
            )
        self.assertEqual(response.status_code, 502)

    def test_post_analyze_without_token_returns_401(self):
        response = self.client.post(
            "/api/v1/wazuh/analyze",
            json={"limit": 10, "since_minutes": 30},
        )
        self.assertEqual(response.status_code, 401)

    def test_post_analyze_insufficient_scope_returns_403(self):
        with patch(
            "app.core.api_auth.verify_token",
            side_effect=PermissionError("insufficient scope"),
        ):
            response = self._post_analyze()
        self.assertEqual(response.status_code, 403)

    def test_post_analyze_no_events_returns_404(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[]),
            ),
        ):
            response = self._post_analyze()
        self.assertEqual(response.status_code, 404)

    def test_post_analyze_relay_error_returns_502(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(
                    side_effect=WazuhRelayError("relay unavailable")
                ),
            ),
        ):
            response = self._post_analyze()
        self.assertEqual(response.status_code, 502)

    def test_post_analyze_history_failure_returns_503(self):
        orchestrator = SimpleNamespace(
            analyze=AsyncMock(return_value=self._analysis_result())
        )
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[self.event]),
            ),
            patch(
                "app.api.wazuh.SecurityAnalysisOrchestrator",
                return_value=orchestrator,
            ),
            patch(
                "app.api.wazuh.asyncio.to_thread",
                new=AsyncMock(
                    side_effect=sqlite3.OperationalError("test failure")
                ),
            ),
        ):
            response = self._post_analyze()

        self.assertEqual(response.status_code, 503)
        self.assertEqual(
            response.json()["detail"],
            "Analysis succeeded but history could not be saved",
        )


if __name__ == "__main__":
    unittest.main()
PY

echo "===== 1. TARGETED WAZUH API EDGE TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_wazuh_api_edges.py' -v
TARGET_RC=$?
echo "TARGETED_TEST_EXIT=$TARGET_RC"

if [ "$TARGET_RC" -eq 0 ]; then
    echo
    echo "===== 2. FULL TEST SUITE ====="
    PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
      -s "$ROOT/tests" -p 'test_*.py' -v
    FULL_RC=$?
    echo "FULL_TEST_EXIT=$FULL_RC"
else
    echo "FULL_TEST_SKIPPED=targeted tests failed"
fi

echo
echo "===== 3. NEW TEST FILE METADATA ====="
stat -c 'FILE=%n OWNER=%U:%G MODE=%a SIZE=%s' \
  "$ROOT/tests/test_wazuh_api_edges.py"
sha256sum "$ROOT/tests/test_wazuh_api_edges.py"
```

| 確かめた動作 | 結果 |
|---|---|
| イベントの取得 | `200` |
| 認証なし・無効なトークン | `401` |
| 権限の不足 | `403` |
| Relay からの取得の失敗 | `502` |
| 分析するイベントが無い | `404` |
| 履歴の保存の失敗 | `503` |
| 新しいテスト | 10件 合格 |
| 全テスト | 68件 合格 |

# 第2章　AI に渡す入力の食い違いを直す

## 2.1　分析を通す前の確認

実際のイベントを分析の API に送ると、AI のモデルの呼び出しと、分析の履歴の DB への保存が起きます。いきなり送らず、先に分析の作りを確かめます。

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager

echo "===== 1. AI ANALYSIS ENGINE IMPLEMENTATION ====="
nl -ba "$ROOT/app/services/ai_analysis.py" | sed -n '1,280p'

echo
echo "===== 2. AI ANALYSIS CONFIGURATION REFERENCES ====="
grep -RniE \
  'OLLAMA|OPENAI|BASE_URL|MODEL_NAME|AI_PROVIDER|AI_MODEL|analyze_events|_analyze_events_unlimited' \
  "$ROOT/app" --include='*.py' \
  | head -160

echo
echo "===== 3. ORCHESTRATOR AND AGENT CALL CHAIN ====="
nl -ba "$ROOT/app/agents/security_analysis_orchestrator.py" | sed -n '1,240p'
nl -ba "$ROOT/app/agents/threat_analysis.py" | sed -n '1,240p'

echo
echo "===== 4. ENVIRONMENT VARIABLE NAMES ONLY ====="
systemctl show ai-defense-manager.service \
  -p EnvironmentFiles --no-pager
systemctl show ai-defense-manager.service \
  -p Environment --no-pager |
  sed -E 's/=[^ ]+/=<REDACTED>/g'

echo
echo "===== INSPECTION COMPLETE ====="
```

**このままでは、実際のイベントの分析が失敗する見込みでした。** Relay から取得した100件すべてに `agent_name` が入っている一方、`_build_event_payload()` は、`agent_name`・`source_ip`・`destination_ip` のどれかを持つ Wazuh のイベントを拒否する作りだったからです（第48部で入れた守り）。第73部でこれらの項目を足したことと、AI の分析の側の入力の制限が食い違っていました。

## 2.2　直し方

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager

echo "===== 1. AI ANALYSIS TEST FILES ====="
find "$ROOT/tests" -maxdepth 1 -type f \
  -name '*ai_analysis*' -o -name '*log_analysis*' \
  | sort

echo
echo "===== 2. EXISTING AI PAYLOAD TESTS ====="
grep -RniE \
  '_build_event_payload|prohibited identity|agent_name|source_ip|destination_ip|sanitize_event_summary' \
  "$ROOT/tests" --include='*.py' \
  | head -200

echo
echo "===== 3. AI ANALYSIS TEST SOURCE ====="
for f in "$ROOT/tests/test_ai_analysis.py" \
         "$ROOT/tests/test_log_analysis_agent.py"; do
  if [ -f "$f" ]; then
    echo "--- $f ---"
    nl -ba "$f" | sed -n '1,300p'
  fi
done

echo
echo "===== INSPECTION COMPLETE ====="
```

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager

echo "===== 1. EVENT SANITIZER IMPLEMENTATION ====="
nl -ba "$ROOT/app/services/event_sanitizer.py" | sed -n '1,300p'

echo
echo "===== 2. SANITIZER TESTS ====="
grep -RniE \
  'sanitize_event_summary|sanitize_analysis_text|event_summary|source_ip|destination_ip|agent_name' \
  "$ROOT/tests" --include='*.py' \
  | head -240

echo
echo "===== 3. SECURITY EVENT SCHEMA ====="
nl -ba "$ROOT/app/schemas/security_event.py" | sed -n '1,280p'

echo
echo "===== INSPECTION COMPLETE ====="
```

`event_sanitizer.py` は、イベントの要約の中の IPv4・IPv6 のアドレスをすでに `[REDACTED_IP]` に置き換えます。また、`_build_event_payload()` は AI に送る項目を許可リストで組み立てています。そこで、次のように直します。

- `SecurityEvent` と API のレスポンスには、`agent_name`・IP アドレスを持たせたままにする
- AI に送る中身には、それらの項目を入れない（許可リストのまま）
- 項目があることを理由に、分析全体を拒否しない
- イベントの要約の伏せ字は今までどおり

変えるのは `app/services/ai_analysis.py` と、新しいテスト `tests/test_ai_analysis_payload.py` の2つです。

## 2.3　直して試す

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager

python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-manager/app/services/ai_analysis.py")
s = p.read_text()
old = '''    if event.source == "wazuh":
        if event.event_category not in _ALLOWED_WAZUH_CATEGORIES:
            raise AIAnalysisError("Invalid Wazuh event category")
        if (
            event.agent_name is not None
            or event.source_ip is not None
            or event.destination_ip is not None
        ):
            raise AIAnalysisError(
                "Wazuh event contains prohibited identity or IP fields"
            )

'''
new = '''    if event.source == "wazuh":
        if event.event_category not in _ALLOWED_WAZUH_CATEGORIES:
            raise AIAnalysisError("Invalid Wazuh event category")

'''
if old not in s:
    raise SystemExit("Expected source block not found; no files changed")
s = s.replace(old, new, 1)
p.write_text(s)

q = Path("/opt/ai-defense-manager/tests/test_ai_analysis_payload.py")
if q.exists():
    raise SystemExit("Test file already exists; refusing to overwrite")

q.write_text('''import unittest

from app.schemas.security_event import SecurityEvent
from app.services.ai_analysis import AIAnalysisError, _build_event_payload


class TestAIAnalysisPayload(unittest.TestCase):
    def test_identity_fields_do_not_block_wazuh_payload(self):
        event = SecurityEvent(
            source="wazuh",
            severity="high",
            rule_id="5710",
            agent_id="001",
            agent_name="worker-01",
            source_ip="203.0.113.10",
            destination_ip="192.0.2.20",
            event_category="authentication",
            event_summary="SSH authentication failure",
        )

        payload = _build_event_payload(event)

        self.assertEqual(payload["event_category"], "authentication")
        self.assertNotIn("agent_name", payload)
        self.assertNotIn("agent_id", payload)
        self.assertNotIn("source_ip", payload)
        self.assertNotIn("destination_ip", payload)

    def test_ip_addresses_in_summary_are_redacted(self):
        event = SecurityEvent(
            source="wazuh",
            severity="medium",
            event_category="authentication",
            event_summary="Failed login from 203.0.113.10 to 2001:db8::1",
            agent_name="worker-01",
            source_ip="203.0.113.10",
            destination_ip="2001:db8::1",
        )

        payload = _build_event_payload(event)

        self.assertNotIn("203.0.113.10", payload["event_summary"])
        self.assertNotIn("2001:db8::1", payload["event_summary"])
        self.assertEqual(payload["event_summary"].count("[REDACTED_IP]"), 2)

    def test_rejects_unsupported_wazuh_category(self):
        event = SecurityEvent(
            source="wazuh",
            severity="low",
            event_category="unsupported-category",
            event_summary="Synthetic test event",
        )

        with self.assertRaises(AIAnalysisError):
            _build_event_payload(event)

    def test_non_wazuh_event_keeps_existing_payload_behavior(self):
        event = SecurityEvent(
            source="prometheus",
            severity="low",
            event_category="authentication",
            event_summary="Synthetic test event",
            agent_name="worker-01",
        )

        payload = _build_event_payload(event)

        self.assertNotIn("agent_name", payload)
        self.assertEqual(payload["event_summary"], "Synthetic test event")


if __name__ == "__main__":
    unittest.main()
''')
print("APPROVED_FILES_UPDATED=2")
PY
WRITE_RC=$?
echo "WRITE_EXIT=$WRITE_RC"
[ "$WRITE_RC" -eq 0 ] || exit "$WRITE_RC"

echo
echo "===== 1. SYNTAX CHECK ====="
"$ROOT/venv/bin/python" -m py_compile \
  "$ROOT/app/services/ai_analysis.py" \
  "$ROOT/tests/test_ai_analysis_payload.py"
SYNTAX_RC=$?
echo "SYNTAX_EXIT=$SYNTAX_RC"

echo
echo "===== 2. TARGETED TESTS ====="
cd "$ROOT" || exit 1
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  test_ai_analysis_payload -v
TARGETED_RC=$?
echo "TARGETED_TEST_EXIT=$TARGETED_RC"

echo
echo "===== 3. FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v
FULL_RC=$?
echo "FULL_TEST_EXIT=$FULL_RC"

echo
echo "===== 4. FILE METADATA AND HASHES ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  "$ROOT/app/services/ai_analysis.py" \
  "$ROOT/tests/test_ai_analysis_payload.py"
sha256sum \
  "$ROOT/app/services/ai_analysis.py" \
  "$ROOT/tests/test_ai_analysis_payload.py"

echo
echo "===== 5. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts --no-pager

echo
echo "===== EXIT SUMMARY ====="
echo "SYNTAX_EXIT=$SYNTAX_RC"
echo "TARGETED_TEST_EXIT=$TARGETED_RC"
echo "FULL_TEST_EXIT=$FULL_RC"
```

構文の確認は合格でしたが、テストのモジュールの名前の指定のしかたのせいで、対象のテストが見つかりませんでした（テストの失敗ではありません）。`unittest discover` でファイルを指定し、root で確かめ直します。

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

echo "===== TARGETED TEST ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover -s "$ROOT/tests" -p 'test_ai_analysis_payload.py' -v
echo "TARGETED_EXIT=$?"

echo "===== FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover -s "$ROOT/tests" -p 'test_*.py' -v
echo "FULL_EXIT=$?"

echo "===== FILE HASHES ====="
sha256sum "$ROOT/app/services/ai_analysis.py" "$ROOT/tests/test_ai_analysis_payload.py"

echo "===== SERVICE STATE ====="
systemctl show ai-defense-manager.service -p ActiveState -p SubState -p MainPID -p NRestarts --no-pager

echo "===== COMPLETE ====="
```

| 確認した項目 | 結果 |
|---|---|
| AI に送る中身の新しいテスト | 4件 合格 |
| 全テスト | 72件 合格 |
| `ai-defense-manager.service` | `active`、`NRestarts=0` |

イベントの要約の中の IPv4・IPv6 のアドレスが伏せ字になり、ホスト名・IP アドレスの項目が AI に送る中身に入らないことを、テストで確かめました。

# 第3章　実際のイベントを1回だけ分析する

## 3.1　直前の確認

Ollama に `qwen3:8b` があるか、実際のイベント20件以内がすべて AI に送る形に変えられるかを確かめます。

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" - <<'PY'
import asyncio
from collections import Counter

import httpx

from app.core.config import settings
from app.services.wazuh_relay import fetch_wazuh_events
from app.services.ai_analysis import MODEL_NAME, _build_event_payload

async def main():
    print("===== 1. OLLAMA MODEL AVAILABILITY =====")
    url = f"{str(settings.ollama_base_url).rstrip('/')}/api/tags"
    try:
        async with httpx.AsyncClient(timeout=10) as client:
            response = await client.get(url)
            response.raise_for_status()
            models = response.json().get("models", [])
        names = [item.get("name", "") for item in models]
        matches = [name for name in names if name == MODEL_NAME or name.startswith(MODEL_NAME + ":")]
        print(f"EXPECTED_MODEL={MODEL_NAME}")
        print(f"MODEL_PRESENT={bool(matches)}")
        print(f"AVAILABLE_MODEL_COUNT={len(names)}")
    except Exception as exc:
        print(f"OLLAMA_PREFLIGHT=FAILED ({type(exc).__name__})")
        return

    print()
    print("===== 2. LIVE WAZUH EVENT PREFLIGHT =====")
    try:
        events = await fetch_wazuh_events(limit=20, since_minutes=60)
        print(f"EVENT_COUNT={len(events)}")
        print(f"SEVERITIES={dict(Counter(e.severity for e in events))}")
        print(f"CATEGORIES={dict(Counter(e.event_category for e in events))}")
        print(f"EVENTS_WITH_AGENT_ID={sum(e.agent_id is not None for e in events)}")
        print(f"EVENTS_WITH_AGENT_NAME={sum(e.agent_name is not None for e in events)}")
        print(f"EVENTS_WITH_SOURCE_IP={sum(e.source_ip is not None for e in events)}")
        print(f"EVENTS_WITH_DESTINATION_IP={sum(e.destination_ip is not None for e in events)}")

        converted = 0
        rejected = 0
        for event in events:
            try:
                _build_event_payload(event)
                converted += 1
            except Exception:
                rejected += 1

        print(f"AI_PAYLOAD_READY={converted}")
        print(f"AI_PAYLOAD_REJECTED={rejected}")
    except Exception as exc:
        print(f"RELAY_PREFLIGHT=FAILED ({type(exc).__name__})")

asyncio.run(main())
PY
```

| 項目 | 結果 |
|---|---|
| Ollama の `qwen3:8b` | 有り |
| Wazuh のイベントの取得 | 20件 |
| AI に送る形への変換 | 20件 成功（拒否0件） |
| `agent_id`・`agent_name` | 全件に有り |
| 送信元・宛先の IP | この20件には無し |

## 3.2　分析する

統括のエージェントを直接呼び、Ollama の `qwen3:8b` で1回だけ分析します。分析の履歴の保存・API を通した実行・防御の操作はしません。出力には、イベントの ID・IP アドレス・ホスト名・認証情報を出しません。

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" - <<'PY'
import asyncio
from collections import Counter

from app.schemas.analysis import AIAnalysisRequest
from app.agents.security_analysis_orchestrator import SecurityAnalysisOrchestrator
from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    print("===== LIVE AI ANALYSIS: ONE RUN =====")

    events = await fetch_wazuh_events(limit=20, since_minutes=60)
    if not events:
        print("RESULT=NO_EVENTS")
        return

    request = AIAnalysisRequest(
        events=events,
        requested_language="ja",
        analysis_context="直近のWazuhセキュリティイベントを分析してください。"
    )

    print(f"INPUT_EVENT_COUNT={len(events)}")
    print(f"INPUT_SEVERITIES={dict(Counter(e.severity for e in events))}")

    result = await SecurityAnalysisOrchestrator().analyze(request)

    proposal = result.proposal
    policy = result.policy_decision
    correlation = result.correlation

    print()
    print("===== AI PROPOSAL =====")
    print(f"SUMMARY_LENGTH={len(proposal.summary)}")
    print(f"SEVERITY={proposal.severity}")
    print(f"CONFIDENCE={proposal.confidence}")
    print(f"RECOMMENDED_ACTION={proposal.recommended_action.value}")
    print(f"EVIDENCE_COUNT={len(proposal.evidence_event_ids)}")
    print(f"REQUIRES_HUMAN_APPROVAL={proposal.requires_human_approval}")

    print()
    print("===== INCIDENT CORRELATION =====")
    print(f"CLUSTER_COUNT={len(correlation.clusters)}")
    print(f"UNCORRELATED_EVENT_COUNT={len(correlation.uncorrelated_event_ids)}")
    print(f"CLUSTER_SIZES={[len(c.event_ids) for c in correlation.clusters]}")

    print()
    print("===== DEFENSE POLICY =====")
    print(f"POLICY_ALLOWED={policy.allowed}")
    print(f"POLICY_REASON={policy.reason}")
    print(f"ACTION_PROPOSAL_CREATED={policy.action_proposal is not None}")

    print()
    print("===== EXECUTION SAFETY =====")
    print("DATABASE_SAVE=NOT_PERFORMED")
    print("DEFENSIVE_ACTION=NOT_EXECUTED")
    print("API_ENDPOINT=NOT_CALLED")
    print("RESULT=SUCCESS")

asyncio.run(main())
PY
```

| 項目 | 結果 |
|---|---|
| 入力のイベント | 20件 |
| AI の判定の重大度 | `low` |
| 信頼度 | 0.95 |
| 推奨の操作 | `no_action` |
| 証拠のイベント | 18件 |
| 相関のクラスター | 2つ（17件・2件）、相関なし1件 |
| 防御の判断 | 許可（`no action required`）。操作の提案は作られない |

**実際の Wazuh のイベントを、変換・相関・AI の脅威の分析・防御の判断まで通せました。**

# 第4章　IP の遮断の条件を強くする

## 4.1　重大度の高いイベントがあるか

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" - <<'PY'
import asyncio
from collections import Counter
from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    print("===== HIGH-SEVERITY EVENT DISCOVERY =====")
    events = await fetch_wazuh_events(limit=100, since_minutes=1440)

    print(f"EVENT_COUNT={len(events)}")
    print(f"SEVERITY_COUNTS={dict(Counter(e.severity for e in events))}")
    print(f"CATEGORY_COUNTS={dict(Counter(e.event_category for e in events))}")
    print(f"RULE_ID_COUNTS={dict(Counter(e.rule_id or 'none' for e in events).most_common(20))}")

    high = [e for e in events if e.severity in ("high", "critical")]
    print(f"HIGH_CRITICAL_COUNT={len(high)}")
    print(f"HIGH_CRITICAL_RULE_IDS={dict(Counter(e.rule_id or 'none' for e in high))}")
    print(f"HIGH_CRITICAL_CATEGORIES={dict(Counter(e.event_category for e in high))}")

    print("DATABASE_ACCESS=NOT_PERFORMED")
    print("CONFIGURATION_CHANGE=NOT_PERFORMED")

asyncio.run(main())
PY
```

直近24時間の100件のうち、重大度 `high`・`critical` のイベントは0件でした（`low` 97件・`info` 3件）。重大度を人工的に上げて実際のイベントとして扱うことは避け、合成したイベントを使ったテストで確かめることにします。

## 4.2　今の防御の判断の作り

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

echo "===== 1. DEFENSE POLICY IMPLEMENTATION ====="
sed -n '1,280p' app/agents/defense_policy.py

echo
echo "===== 2. EXISTING POLICY TESTS ====="
sed -n '1,360p' tests/test_defense_policy_agent.py

echo
echo "===== 3. RELATED SCHEMAS AND ENUMS ====="
grep -R -n -E 'class (AIAnalysisProposal|ActionProposal|SecurityEvent|IncidentCluster|RecommendedAction|ActionType)|TEMPORARY_BLOCK_IP|requires_human_approval' \
    app/schemas app/agents --include='*.py' | head -160

echo
echo "===== 4. WORKTREE STATUS ====="
git status --short 2>/dev/null || echo "GIT_STATUS_UNAVAILABLE"

echo
echo "READ_ONLY_INSPECTION=COMPLETE"
```

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

echo "===== 1. SECURITY EVENT SCHEMA ====="
sed -n '1,240p' app/schemas/security_event.py

echo
echo "===== 2. AI PROPOSAL SCHEMA ====="
sed -n '1,200p' app/schemas/analysis_proposal.py

echo
echo "===== 3. ACTION PROPOSAL SCHEMA ====="
sed -n '1,180p' app/schemas/action.py

echo
echo "===== 4. INCIDENT CORRELATION IMPLEMENTATION ====="
sed -n '1,300p' app/agents/incident_correlation.py

echo
echo "===== 5. WAZUH EVENT SEVERITY CONVERSION ====="
grep -n -A35 -B10 'def _severity\|def _convert_alert' app/services/wazuh_relay.py

echo
echo "READ_ONLY_INSPECTION=COMPLETE"
```

| すでに保証されている条件 | 足す条件 |
|---|---|
| 遮断の対象はグローバルな IP だけ、TTL は1〜900秒 | 証拠のイベントの重大度がすべて `high` か `critical` |
| 証拠は2件以上で、同じ相関のクラスターの中 | 証拠のイベントの送信元の IP が対象の IP と一致するものが2件以上 |
| 信頼度 0.90 以上、提案の重大度が `high`・`critical` | 条件を満たさないときは拒否し、操作の提案を作らない |
| 操作の提案は必ず `PENDING` で、人間の承認が要る | |

今までは AI の提案の重大度だけを見ていて、証拠のイベントそのものの重大度や、遮断する IP が証拠に実際にあるかは確かめていませんでした。

## 4.3　条件を足す

変えるのは `app/agents/defense_policy.py` と `tests/test_defense_policy_agent.py` の2つです。

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

"$ROOT/venv/bin/python" - <<'PY'
from pathlib import Path

policy_path = Path("app/agents/defense_policy.py")
test_path = Path("tests/test_defense_policy_agent.py")

policy = policy_path.read_text()
tests = test_path.read_text()

old_import = "from dataclasses import dataclass\n"
new_import = "from dataclasses import dataclass\nfrom ipaddress import ip_address\n"

old_policy = '''            if not matching_cluster:
                return DefensePolicyDecision(
                    False,
                    "IP blocking evidence must belong to one correlated incident",
                )

        try:
'''
new_policy = '''            if not matching_cluster:
                return DefensePolicyDecision(
                    False,
                    "IP blocking evidence must belong to one correlated incident",
                )

            evidence_events = [
                event for event in request.events
                if event.event_id in evidence_set
            ]
            if any(event.severity not in self.BLOCK_SEVERITIES for event in evidence_events):
                return DefensePolicyDecision(
                    False,
                    "IP blocking evidence events must all be high or critical",
                )

            target_ip = str(ip_address(proposal.target_ip))
            matching_source_ip_count = sum(
                event.source_ip is not None
                and str(ip_address(event.source_ip)) == target_ip
                for event in evidence_events
            )
            if matching_source_ip_count < 2:
                return DefensePolicyDecision(
                    False,
                    "IP blocking requires at least two evidence events from the target source IP",
                )

        try:
'''

old_fixture = '''                severity="high",
                agent_id="agent-1",
'''
new_fixture = '''                severity="high",
                source_ip="8.8.8.8",
                agent_id="agent-1",
'''

if old_import not in policy:
    raise SystemExit("PATCH_ABORTED: import anchor not found")
if old_policy not in policy:
    raise SystemExit("PATCH_ABORTED: policy anchor not found")
if old_fixture not in tests:
    raise SystemExit("PATCH_ABORTED: test fixture anchor not found")

policy = policy.replace(old_import, new_import, 1)
policy = policy.replace(old_policy, new_policy, 1)
tests = tests.replace(old_fixture, new_fixture, 1)

new_tests = '''
    def test_block_rejects_low_severity_evidence_event(self):
        events = [
            self.events[0],
            self.events[1].model_copy(update={"severity": "low"}),
        ]
        request = AIAnalysisRequest(events=events)
        result = self.agent.evaluate(
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                target_ip="8.8.8.8",
                ttl_seconds=300,
            ),
            request,
            self.correlation,
        )
        self.assertFalse(result.allowed)
        self.assertIsNone(result.action_proposal)
        self.assertIn("evidence events", result.reason)

    def test_block_rejects_target_ip_not_matching_evidence(self):
        events = [
            self.events[0],
            self.events[1].model_copy(update={"source_ip": "1.1.1.1"}),
        ]
        request = AIAnalysisRequest(events=events)
        result = self.agent.evaluate(
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                target_ip="8.8.8.8",
                ttl_seconds=300,
            ),
            request,
            self.correlation,
        )
        self.assertFalse(result.allowed)
        self.assertIsNone(result.action_proposal)
        self.assertIn("target source IP", result.reason)

    def test_block_requires_two_matching_source_ips(self):
        events = [
            self.events[0],
            self.events[1].model_copy(update={"source_ip": "1.1.1.1"}),
        ]
        request = AIAnalysisRequest(events=events)
        result = self.agent.evaluate(
            self.proposal(
                RecommendedAction.TEMPORARY_BLOCK_IP,
                target_ip="8.8.8.8",
                ttl_seconds=300,
            ),
            request,
            self.correlation,
        )
        self.assertFalse(result.allowed)
        self.assertIsNone(result.action_proposal)
        self.assertIn("at least two evidence events", result.reason)

'''

anchor = '''    def test_unknown_correlation_event_is_rejected(self):
'''
if anchor not in tests:
    raise SystemExit("PATCH_ABORTED: test insertion anchor not found")

tests = tests.replace(anchor, new_tests + anchor, 1)

policy_path.write_text(policy)
test_path.write_text(tests)

print("POLICY_FILE_UPDATED=YES")
print("TEST_FILE_UPDATED=YES")
print("MODIFIED_FILES=2")
PY
PATCH_RC=$?
if [ "$PATCH_RC" -ne 0 ]; then
    echo "PATCH_EXIT=$PATCH_RC"
    exit "$PATCH_RC"
fi

echo
echo "===== 1. TARGETED DEFENSE POLICY TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
    tests.test_defense_policy_agent -v
TARGET_RC=$?
echo "TARGETED_TEST_EXIT=$TARGET_RC"

echo
echo "===== 2. FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
    -s "$ROOT/tests" -p 'test_*.py' -v
FULL_RC=$?
echo "FULL_TEST_EXIT=$FULL_RC"

echo
echo "===== 3. FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
    app/agents/defense_policy.py \
    tests/test_defense_policy_agent.py

echo
echo "===== 4. SERVICE STATE (READ ONLY) ====="
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service \
    -p ActiveState -p SubState -p NRestarts --no-pager

echo
echo "TARGETED_AND_FULL_TESTS_COMPLETE"
```

| テスト | 結果 |
|---|---|
| `DefensePolicyAgent` | 17件 合格（足した3件を含む） |
| 全テスト | **75件 合格** |

足した3件は、重大度が `high` でない証拠のイベントを拒否する・対象の IP と証拠の送信元の IP が一致しないときに拒否する・一致する送信元の IP が2件より少ないときに拒否する、です。

# おわりに

第75部で、実際のイベントを AI の分析に通せるようにし、IP の遮断の条件を強くしました。

| 項目 | 結果 |
|---|---|
| Wazuh の API の境目 | 新しいテスト10件（`200`・`401`・`403`・`404`・`502`・`503`） |
| AI に送る中身 | `agent_name`・IP は送らないが、あっても分析を拒否しない |
| 実際のイベントの分析 | 20件、`low`・信頼度 0.95・`no_action` |
| IP の遮断の条件 | 証拠の重大度と送信元の IP の一致を追加 |
| テスト | 全75件 合格 |

次の第76部では、承認待ちの操作の提案を承認・拒否する仕組みを作ります。
