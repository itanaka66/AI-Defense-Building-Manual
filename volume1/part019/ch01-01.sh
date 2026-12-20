# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 1: Reviewing Storage and Input
# Section: 1.1 SQLite Columns
# Run on: ai-defense-manager VM 230 (root)
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
conn = sqlite3.connect(f"file:{db}?mode=ro", uri=True)

for table in (
    "analysis_runs",
    "analysis_evidence",
    "action_proposals",
    "action_approvals",
    "audit_logs",
):
    print(f"\n[{table}]")
    for row in conn.execute(f"PRAGMA table_info({table})"):
        print(f"  {row[1]} ({row[2]})")

conn.close()
PY
