---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 75: Running Real Events Through AI Analysis"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 75 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 74 we restarted the Wazuh Manager, and events reach VM 230 again. Here we run those events through AI analysis.

1. Add tests for the edges of the Wazuh API (authentication, fetch failures, no events, save failures)
2. Fix the mismatch whereby AI analysis is rejected when the `agent_name` and IP addresses added in Part 73 are present
3. Analyze 20 real Wazuh events once with Ollama's `qwen3:8b`
4. Add conditions on the severity of the evidence events and on matching source IPs to IP blocking proposals

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root. When logged in as `aidefense`, become root with `sudo -i`)

> **Caution:** `/opt/ai-defense-manager/tests` and the source files cannot be read as `aidefense`. Run the tests as root (the permissions are not changed).

# Chapter 1: Tests for the Edges of the Wazuh API

## 1.1 The Current Implementation and Tests

> **Run on: VM 230**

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

> **Run on: VM 230**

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

> **Run on: VM 230**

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

| Endpoint | Scope | Processing |
|---|---|---|
| `GET /api/v1/wazuh/events` | `read` | fetch events from the Relay |
| `POST /api/v1/wazuh/analyze` | `analyze` | fetch → correlation → threat analysis → defense decision → save history |

The analysis itself is checked by the existing tests, but there were no tests for the HTTP edges (authentication, fetch failures, no events, save failures) or for `GET /api/v1/wazuh/events`.

## 1.2 Adding Tests

We add just one new test file, `tests/test_wazuh_api_edges.py`. No existing source or settings are changed, and there is no connection to the Relay, the Wazuh Manager or the real DB.

> **Run on: VM 230**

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

| Behavior checked | Result |
|---|---|
| Fetching events | `200` |
| No authentication, invalid token | `401` |
| Insufficient permission | `403` |
| Failure to fetch from the Relay | `502` |
| No events to analyze | `404` |
| Failure to save history | `503` |
| New tests | 10 passed |
| All tests | 68 passed |

# Chapter 2: Fixing the Mismatch in the Input Passed to the AI

## 2.1 Checking Before Running the Analysis

Sending real events to the analysis API calls the AI model and saves the analysis history to the DB. Rather than sending them right away, we first check how the analysis is built.

> **Run on: VM 230**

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

**As things stood, analysis of real events was expected to fail.** All 100 events fetched from the Relay contain `agent_name`, while `_build_event_payload()` was built to reject any Wazuh event that has any of `agent_name`, `source_ip` or `destination_ip` (a safeguard added in Part 48). Adding these fields in Part 73 was at odds with the input restriction on the AI analysis side.

## 2.2 How to Fix It

> **Run on: VM 230**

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

> **Run on: VM 230**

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

`event_sanitizer.py` already replaces IPv4 and IPv6 addresses in event summaries with `[REDACTED_IP]`. Also, `_build_event_payload()` assembles the fields sent to the AI from an allowlist. So we fix it as follows.

- Keep `agent_name` and the IP addresses in `SecurityEvent` and the API response
- Do not put those fields in what is sent to the AI (keep the allowlist)
- Do not reject the whole analysis because the fields are present
- Masking of event summaries stays as before

Two files change: `app/services/ai_analysis.py` and the new test `tests/test_ai_analysis_payload.py`.

## 2.3 Fixing and Testing

> **Run on: VM 230**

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

The syntax check passed, but because of the way the test module name was specified, the target tests were not found (this is not a test failure). We specify the file with `unittest discover` and check again as root.

> **Run on: VM 230**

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

| Item checked | Result |
|---|---|
| New tests for what is sent to the AI | 4 passed |
| All tests | 72 passed |
| `ai-defense-manager.service` | `active`, `NRestarts=0` |

The tests confirmed that IPv4 and IPv6 addresses in event summaries are masked and that the host name and IP address fields are not included in what is sent to the AI.

# Chapter 3: Analyzing Real Events Once

## 3.1 Checks Just Before

We check that Ollama has `qwen3:8b`, and that up to 20 real events can all be converted into the form sent to the AI.

> **Run on: VM 230**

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

| Item | Result |
|---|---|
| Ollama's `qwen3:8b` | present |
| Fetching Wazuh events | 20 |
| Conversion into the form sent to the AI | 20 succeeded (0 rejected) |
| `agent_id` and `agent_name` | present in all |
| Source and destination IPs | none in these 20 |

## 3.2 Analyzing

We call the orchestration agent directly and analyze once with Ollama's `qwen3:8b`. No analysis history is saved, nothing is run through the API, and no defensive actions are taken. The output shows no event IDs, IP addresses, host names or credentials.

> **Run on: VM 230**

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

| Item | Result |
|---|---|
| Input events | 20 |
| Severity judged by the AI | `low` |
| Confidence | 0.95 |
| Recommended action | `no_action` |
| Evidence events | 18 |
| Correlation clusters | 2 (17 and 2 events), 1 uncorrelated |
| Defense decision | allowed (`no action required`); no action proposal is created |

**We were able to take real Wazuh events through conversion, correlation, AI threat analysis and the defense decision.**

# Chapter 4: Strengthening the IP Blocking Conditions

## 4.1 Whether There Are High-Severity Events

> **Run on: VM 230**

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

Of the 100 events in the last 24 hours, 0 had severity `high` or `critical` (97 `low`, 3 `info`). We avoid artificially raising the severity and treating them as real events, and check with tests that use synthetic events instead.

## 4.2 How the Current Defense Decision Works

> **Run on: VM 230**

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

> **Run on: VM 230**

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

| Conditions already guaranteed | Conditions to add |
|---|---|
| Blocking targets are global IPs only; TTL is 1–900 seconds | the severity of every evidence event is `high` or `critical` |
| Two or more pieces of evidence, within the same correlation cluster | two or more evidence events whose source IP matches the target IP |
| Confidence 0.90 or higher; the proposal's severity is `high` or `critical` | when the conditions are not met, reject and create no action proposal |
| Action proposals are always `PENDING` and need human approval | |

Until now, only the severity of the AI's proposal was checked; neither the severity of the evidence events themselves nor whether the IP to be blocked actually appears in the evidence was checked.

## 4.3 Adding the Conditions

Two files change: `app/agents/defense_policy.py` and `tests/test_defense_policy_agent.py`.

> **Run on: VM 230**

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

| Tests | Result |
|---|---|
| `DefensePolicyAgent` | 17 passed (including the 3 added) |
| All tests | **75 passed** |

The 3 added tests reject evidence events whose severity is not `high`, reject when the target IP does not match the source IPs of the evidence, and reject when fewer than two source IPs match.

# Closing Notes

In Part 75 we made it possible to run real events through AI analysis and strengthened the IP blocking conditions.

| Item | Result |
|---|---|
| Edges of the Wazuh API | 10 new tests (`200`, `401`, `403`, `404`, `502`, `503`) |
| What is sent to the AI | `agent_name` and IPs are not sent, but their presence does not cause the analysis to be rejected |
| Analysis of real events | 20 events, `low`, confidence 0.95, `no_action` |
| IP blocking conditions | added evidence severity and source IP matching |
| Tests | all 75 passed |

In the next part, Part 76, we build a mechanism for approving and rejecting action proposals awaiting approval.
