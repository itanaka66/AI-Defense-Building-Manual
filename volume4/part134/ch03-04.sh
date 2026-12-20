# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 134 — Chapter 3: Adding Tests
# Section: 3.1 Migrating While Keeping Verification Records
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: match the integration test's parent tables to the real schema
# Changes: only the shadow's tests/test_execution_gateway.py

cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
source = path.read_text()

old = '''                conn.execute("""
                    CREATE TABLE action_proposals (
                        proposal_id TEXT PRIMARY KEY
                    )
                """)
                conn.execute(
                    "INSERT INTO action_proposals (proposal_id) VALUES (?)",
                    ("proposal-1",),
                )
'''

new = '''                conn.execute("""
                    CREATE TABLE analysis_runs (
                        run_id TEXT PRIMARY KEY,
                        request_id TEXT NOT NULL,
                        created_at TEXT NOT NULL,
                        severity TEXT NOT NULL,
                        confidence REAL NOT NULL CHECK(confidence BETWEEN 0 AND 1),
                        summary TEXT NOT NULL,
                        recommended_action TEXT NOT NULL,
                        reasoning TEXT NOT NULL,
                        evidence_count INTEGER NOT NULL,
                        status TEXT NOT NULL DEFAULT 'completed'
                    )
                """)
                conn.execute("""
                    INSERT INTO analysis_runs (
                        run_id, request_id, created_at, severity, confidence,
                        summary, recommended_action, reasoning, evidence_count
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                """, (
                    "run-1", "request-1", "2026-01-01T00:00:00+00:00",
                    "high", 0.95, "test summary", "notify",
                    "migration test", 1,
                ))
                conn.execute("""
                    CREATE TABLE action_proposals (
                        proposal_id TEXT PRIMARY KEY,
                        run_id TEXT NOT NULL UNIQUE,
                        action_type TEXT NOT NULL,
                        target_ip TEXT,
                        ttl_seconds INTEGER,
                        requires_human_approval INTEGER NOT NULL,
                        status TEXT NOT NULL,
                        created_at TEXT NOT NULL,
                        FOREIGN KEY(run_id) REFERENCES analysis_runs(run_id)
                    )
                """)
                conn.execute("""
                    INSERT INTO action_proposals (
                        proposal_id, run_id, action_type, target_ip,
                        ttl_seconds, requires_human_approval, status, created_at
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """, (
                    "proposal-1", "run-1", "notify", None, None,
                    1, "approved", "2026-01-01T00:00:00+00:00",
                ))
'''

count = source.count(old)
if count != 1:
    raise SystemExit(
        f"Safety stop: target is not unique (count={count}). No changes made."
    )

path.write_text(source.replace(old, new, 1))
print("fixture_schema_update: succeeded")
print("replacement_count:", count)
PY
