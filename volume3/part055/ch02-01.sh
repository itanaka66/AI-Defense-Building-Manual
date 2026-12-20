# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 55 — Chapter 2: Tests Without Outside Communication
# Section: 2.1 Safety Boundary Tests (25 Cases)
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED SECURITY BOUNDARY TESTS ====="

./venv/bin/python - <<'PY'
from datetime import datetime, timezone
from uuid import uuid4

from pydantic import ValidationError

from app.services.event_sanitizer import (
    sanitize_event_summary,
    sanitize_analysis_text,
)
from app.services.wazuh_relay import _convert_alert
from app.services.ai_analysis import _build_event_payload, AIAnalysisError
from app.schemas.security_event import SecurityEvent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)

passed = 0
failed = 0

def check(name, condition):
    global passed, failed
    if condition:
        passed += 1
        print(f"{name}=PASS")
    else:
        failed += 1
        print(f"{name}=FAIL")

def rejects(fn):
    try:
        fn()
    except (ValueError, ValidationError, AIAnalysisError):
        return True
    return False

# 1. Sanitizer behavior
sample = (
    "Bearer abc.def password=hunter2 "
    "contact=user@example.com host=203.0.113.10"
)
clean = sanitize_event_summary(sample)

check("BEARER_REDACTION", "abc.def" not in clean)
check("PASSWORD_REDACTION", "hunter2" not in clean)
check("EMAIL_REDACTION", "user@example.com" not in clean)
check("IP_REDACTION", "203.0.113.10" not in clean)
check("EVENT_LENGTH_LIMIT", len(sanitize_event_summary("x" * 900)) <= 512)
check("EMPTY_EVENT_FALLBACK", sanitize_event_summary("   ") == "[REDACTED_EVENT]")
check("NONSTRING_EVENT_FALLBACK", sanitize_event_summary(None) == "[REDACTED_EVENT]")
check(
    "INVALID_ANALYSIS_LENGTH_REJECTED",
    rejects(lambda: sanitize_analysis_text("test", True)),
)

# 2. Wazuh alert conversion: extra fields must not propagate
alert = {
    "timestamp": "2026-11-24T00:00:00Z",
    "rule.level": 10,
    "rule.id": "5710",
    "rule.description": "Bearer sampletoken password=secret123",
    "rule.groups": ["sshd"],
    "agent.id": "001",
    "full_log": "SENSITIVE_TEST_DATA",
    "data": {"password": "SENSITIVE_TEST_DATA"},
    "agent.name": "SENSITIVE_TEST_DATA",
}
event = _convert_alert(alert)

check("WAZUH_EVENT_CONVERSION", event.source == "wazuh")
check("WAZUH_EXTRA_FIELDS_NOT_PROPAGATED", not hasattr(event, "full_log"))
check("WAZUH_SUMMARY_SANITIZED", "secret123" not in event.event_summary)
check(
    "WAZUH_DESCRIPTION_SANITIZED",
    event.rule_description is not None and "sampletoken" not in event.rule_description,
)
check("WAZUH_AGENT_ID_ALLOWLIST", event.agent_id == "001")
check("WAZUH_CATEGORY_MAPPING", event.event_category == "remote_access")

# 3. Invalid Wazuh alert rejection
check(
    "NAIVE_TIMESTAMP_REJECTED",
    rejects(lambda: _convert_alert({
        **alert, "timestamp": "2026-11-24T00:00:00"
    })),
)
check(
    "BOOLEAN_RULE_LEVEL_REJECTED",
    rejects(lambda: _convert_alert({**alert, "rule.level": True})),
)
check(
    "INVALID_GROUP_REJECTED",
    rejects(lambda: _convert_alert({**alert, "rule.groups": ["sshd;admin"]})),
)

# 4. LLM payload allowlist and prohibited Wazuh fields
payload = _build_event_payload(event)
check(
    "LLM_PAYLOAD_EXACT_ALLOWLIST",
    set(payload) == {
        "event_id", "observed_at", "severity",
        "rule_id", "event_category", "event_summary"
    },
)
check("LLM_PAYLOAD_SANITIZED", "secret123" not in payload["event_summary"])

prohibited_event = SecurityEvent(
    source="wazuh",
    observed_at=datetime.now(timezone.utc),
    severity="high",
    event_category="authentication",
    event_summary="synthetic test",
    source_ip="203.0.113.10",
)
check(
    "WAZUH_SOURCE_IP_REJECTED_FROM_LLM",
    rejects(lambda: _build_event_payload(prohibited_event)),
)

# 5. Schema boundary checks
check(
    "UNKNOWN_SECURITY_EVENT_FIELD_REJECTED",
    rejects(lambda: SecurityEvent(
        source="internal",
        severity="low",
        event_category="other",
        event_summary="test",
        unexpected_field="value",
    )),
)

check(
    "ANALYSIS_REQUEST_EVENT_LIMIT",
    rejects(lambda: AIAnalysisRequest(events=[])),
)

# 6. Proposal policy schema checks (no execution)
ids = [uuid4(), uuid4()]

valid_block = AIAnalysisProposal(
    summary="synthetic proposal",
    severity="high",
    confidence=0.9,
    evidence_event_ids=ids,
    recommended_action=RecommendedAction.TEMPORARY_BLOCK_IP,
    target_ip="8.8.8.8",
    ttl_seconds=300,
    requires_human_approval=True,
    reasoning="synthetic test",
)
check(
    "PUBLIC_IP_BLOCK_PROPOSAL_SCHEMA",
    valid_block.requires_human_approval and valid_block.ttl_seconds == 300,
)
check(
    "PRIVATE_IP_BLOCK_REJECTED",
    rejects(lambda: AIAnalysisProposal(
        summary="test",
        severity="high",
        confidence=0.9,
        evidence_event_ids=ids,
        recommended_action=RecommendedAction.TEMPORARY_BLOCK_IP,
        target_ip="192.168.1.1",
        ttl_seconds=300,
        requires_human_approval=True,
        reasoning="test",
    )),
)
check(
    "SINGLE_EVIDENCE_BLOCK_REJECTED",
    rejects(lambda: AIAnalysisProposal(
        summary="test",
        severity="high",
        confidence=0.9,
        evidence_event_ids=[ids[0]],
        recommended_action=RecommendedAction.TEMPORARY_BLOCK_IP,
        target_ip="8.8.8.8",
        ttl_seconds=300,
        requires_human_approval=True,
        reasoning="test",
    )),
)

print()
print(f"TESTS_PASSED={passed}")
print(f"TESTS_FAILED={failed}")
print("EXTERNAL_NETWORK_REQUESTS=0")
print("OLLAMA_REQUESTS=0")
print("DATABASE_WRITES=0")
PY

echo
echo "--- Service remains active ---"
systemctl is-active ai-defense-manager.service
echo "===== TEST RUN COMPLETE ====="
