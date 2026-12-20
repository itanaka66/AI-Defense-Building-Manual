# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 54 — Chapter 2: Adding LLM Output Masking and the Approval Policy
# Section: 2.2 Functional Tests (10 Cases)
# Run on: VM 230
# Script 2 of chapter 2 in this part

echo "===== VM230: LLM OUTPUT AND APPROVAL POLICY TEST ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
import ast
from contextlib import contextmanager
from pathlib import Path
from uuid import uuid4

from app.services.event_sanitizer import (
    sanitize_analysis_text,
    sanitize_event_summary,
)
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.services import analysis_history

passed = 0
failed = 0

def check(name, condition):
    global passed, failed
    print(f"{name}={'PASS' if condition else 'FAIL'}")
    if condition:
        passed += 1
    else:
        failed += 1

# 1. Preserve the established event sanitizer behavior.
event_text = sanitize_event_summary("A" * 600)
check("EVENT_LIMIT_512", len(event_text) == 512)

# 2. LLM output redaction and independent field limits.
summary = sanitize_analysis_text(
    "password=synthetic-secret user@example.com 203.0.113.10",
    2000,
)
reasoning = sanitize_analysis_text(
    "Bearer synthetic.token.value " + ("R" * 5000),
    4000,
)
check(
    "LLM_SUMMARY_REDACTION",
    "synthetic-secret" not in summary
    and "user@example.com" not in summary
    and "203.0.113.10" not in summary,
)
check(
    "LLM_REASONING_REDACTION",
    "synthetic.token.value" not in reasoning
    and "Bearer [REDACTED_SECRET]" in reasoning,
)
check("LLM_SUMMARY_LIMIT", len(sanitize_analysis_text("S" * 3000, 2000)) == 2000)
check("LLM_REASONING_LIMIT", len(reasoning) == 4000)

# 3. Schema permits advisory false for a non-block action;
# server-side persistence must override it.
event_id = uuid4()
request = AIAnalysisRequest(
    events=[{
        "source": "wazuh",
        "observed_at": "2026-11-23T12:00:00Z",
        "severity": "high",
        "rule_id": "5710",
        "event_category": "authentication",
        "event_summary": "Authentication failure",
    }]
)
event_id = request.events[0].event_id

proposal = AIAnalysisProposal(
    summary="password=proposal-secret",
    severity="high",
    confidence=0.9,
    evidence_event_ids=[event_id],
    recommended_action=RecommendedAction.NOTIFY,
    requires_human_approval=False,
    reasoning="Bearer reasoning.secret.value",
)

captured = []

class FakeConnection:
    def execute(self, sql, params=()):
        captured.append((sql, params))
        return self

@contextmanager
def fake_connection():
    yield FakeConnection()

original_connection = analysis_history._connection
analysis_history._connection = fake_connection

try:
    run_id = analysis_history.save_analysis(request, proposal)
finally:
    analysis_history._connection = original_connection

analysis_insert = next(
    params for sql, params in captured if "INSERT INTO analysis_runs" in sql
)
proposal_insert = next(
    params for sql, params in captured if "INSERT INTO action_proposals" in sql
)
approval_insert = next(
    params for sql, params in captured if "INSERT INTO action_approvals" in sql
)

check("SAVE_ANALYSIS_RETURNS_RUN_ID", isinstance(run_id, str) and len(run_id) > 0)
check(
    "DB_SUMMARY_SANITIZED",
    "proposal-secret" not in analysis_insert[5],
)
check(
    "DB_REASONING_SANITIZED",
    "reasoning.secret.value" not in analysis_insert[7],
)
check(
    "DB_NON_NO_ACTION_APPROVAL_FORCED",
    proposal_insert[5] == 1
    and proposal_insert[6] == "pending"
    and approval_insert[2] == "pending",
)

# 4. Static check of the AI return-boundary override.
tree = ast.parse(
    Path("app/services/ai_analysis.py").read_text(encoding="utf-8")
)
source = Path("app/services/ai_analysis.py").read_text(encoding="utf-8")
analyze = next(
    n for n in ast.walk(tree)
    if isinstance(n, ast.AsyncFunctionDef) and n.name == "analyze_events"
)
segment = ast.get_source_segment(source, analyze)
check(
    "AI_RETURN_BOUNDARY_POLICY_PRESENT",
    "model_copy" in segment
    and 'proposal.recommended_action.value != "no_action"' in segment
    and "sanitize_analysis_text(proposal.summary, 2000)" in segment
    and "sanitize_analysis_text(proposal.reasoning, 4000)" in segment,
)

print()
print(f"TESTS_PASSED={passed}")
print(f"TESTS_FAILED={failed}")
print("REAL_DATABASE_ACCESSED=NO")
print("OLLAMA_ACCESSED=NO")
print("LIVE_WAZUH_ACCESSED=NO")
PY

echo
echo "SERVICE_RESTARTED=NO"
echo "SOURCE_MODIFIED_BY_TEST=NO"
