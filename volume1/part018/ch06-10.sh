# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 6: Applying It to the Service
# Section: 6.3 Does Analysis Get Saved?
# Run on: ai-defense-manager VM 230 (root)
# Script 10 of chapter 6 in this part

cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
conn = sqlite3.connect(f"file:{db}?mode=ro", uri=True)

for table in ("analysis_runs", "analysis_evidence", "action_proposals", "action_approvals", "audit_logs"):
    count = conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
    print(f"{table}: {count}")

row = conn.execute("""
    SELECT severity, recommended_action, evidence_count, status
    FROM analysis_runs
    ORDER BY created_at DESC
    LIMIT 1
""").fetchone()

print("LATEST_ANALYSIS:", row)
conn.close()
PY
