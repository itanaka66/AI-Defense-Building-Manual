# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 109 — Chapter 1: Adding a Column to the Analysis History
# Section: 1.1 Saving and Migration
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/analysis_history.py
# Purpose: save the analysis requester's principal ID and a backward-compatible migration
# Changes: shadow source only. No changes to production or the production DB

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/analysis_history.py")
source = path.read_text(encoding="utf-8")

old = '''        if "reason" not in audit_columns:
            conn.execute("ALTER TABLE audit_logs ADD COLUMN reason TEXT")

        migrate_execution_schema(conn)
'''
new = '''        if "reason" not in audit_columns:
            conn.execute("ALTER TABLE audit_logs ADD COLUMN reason TEXT")

        analysis_columns = {
            row["name"]
            for row in conn.execute("PRAGMA table_info(analysis_runs)").fetchall()
        }
        if "actor_principal_id" not in analysis_columns:
            conn.execute(
                "ALTER TABLE analysis_runs ADD COLUMN actor_principal_id TEXT"
            )

        migrate_execution_schema(conn)
'''
assert source.count(old) == 1, "database migration insertion point mismatch"
source = source.replace(old, new)

old = '''def save_analysis(
    request: AIAnalysisRequest,
    proposal: AIAnalysisProposal,
    policy_decision: DefensePolicyDecision,
) -> str:
    event_ids = {event.event_id for event in request.events}
'''
new = '''def save_analysis(
    request: AIAnalysisRequest,
    proposal: AIAnalysisProposal,
    policy_decision: DefensePolicyDecision,
    actor_principal_id: str | None = None,
) -> str:
    if actor_principal_id is not None:
        if (
            not isinstance(actor_principal_id, str)
            or not actor_principal_id
            or actor_principal_id != actor_principal_id.strip()
            or len(actor_principal_id) > 128
            or any(
                ord(char) < 32 or ord(char) == 127
                for char in actor_principal_id
            )
        ):
            raise ValueError("Invalid analysis actor principal identity")

    event_ids = {event.event_id for event in request.events}
'''
assert source.count(old) == 1, "save_analysis signature mismatch"
source = source.replace(old, new)

old = '''            INSERT INTO analysis_runs (
                run_id, request_id, created_at, severity, confidence, summary,
                recommended_action, reasoning, evidence_count, status
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'completed')
'''
new = '''            INSERT INTO analysis_runs (
                run_id, request_id, created_at, severity, confidence, summary,
                recommended_action, reasoning, evidence_count, status,
                actor_principal_id
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'completed', ?)
'''
assert source.count(old) == 1, "analysis_runs insert SQL mismatch"
source = source.replace(old, new)

old = '''                safe_reasoning,
                len(request.events),
            ),
'''
new = '''                safe_reasoning,
                len(request.events),
                actor_principal_id,
            ),
'''
assert source.count(old) == 1, "analysis_runs insert values mismatch"
source = source.replace(old, new)

path.write_text(source, encoding="utf-8")
print("ANALYSIS_HISTORY_PRINCIPAL_STORAGE_UPDATED")
PY

# Shadow syntax check
/opt/ai-defense-manager/venv/bin/python -m py_compile app/services/analysis_history.py
