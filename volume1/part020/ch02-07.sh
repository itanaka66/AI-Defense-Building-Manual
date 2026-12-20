# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 2: Adding an Instruction About Confidence
# Section: 2.3 Applying
# Run on: ai-defense-manager VM 230 (root)
# Script 7 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import sqlite3

db = sqlite3.connect(
    "file:/opt/ai-defense-manager/data/ai-defense.db?mode=ro",
    uri=True
)

for table in (
    "analysis_runs",
    "analysis_evidence",
    "action_proposals",
    "action_approvals",
    "audit_logs",
):
    count = db.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
    print(f"{table}: {count}")

db.close()
print("DATABASE_READ_ONLY_CHECK: OK")
PY
