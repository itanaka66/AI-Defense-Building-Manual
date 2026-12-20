# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 97 — Chapter 4: Checking the Report over HTTP
# Section: 4.3 Audit Records and Consistency in the Shadow DB
# Run on: VM 230
# Script 3 of chapter 4 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow
DB="$SHADOW/data/ai-defense-shadow.db"

runuser -u ai-defense -- env DB="$DB" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import sqlite3

con = sqlite3.connect(f"file:{os.environ['DB']}?mode=ro", uri=True)
con.row_factory = sqlite3.Row

print("===== FOREIGN KEY CHECK =====")
violations = con.execute("PRAGMA foreign_key_check").fetchall()
print("FOREIGN_KEY_VIOLATIONS:", len(violations))
for row in violations[:20]:
    print(tuple(row))

print()
print("===== TABLE COUNTS =====")
tables = [
    "action_approvals",
    "action_proposals",
    "analysis_evidence",
    "analysis_runs",
    "api_tokens",
    "audit_logs",
    "dependency_monitor_history",
    "dependency_monitor_state",
    "execution_records",
    "notification_outbox",
]

for table in tables:
    count = con.execute(
        f'SELECT COUNT(*) FROM "{table}"'
    ).fetchone()[0]
    print(f"{table}: {count}")

print()
print("===== FOREIGN KEY DEFINITIONS =====")
for table in tables:
    refs = con.execute(
        f'PRAGMA foreign_key_list("{table}")'
    ).fetchall()
    for ref in refs:
        print(
            f"{table}.{ref['from']} -> "
            f"{ref['table']}.{ref['to']}"
        )

con.close()

if violations:
    raise SystemExit("FOREIGN_KEY_CHECK_FAILED")

print("SHADOW_DATABASE_REFERENTIAL_INTEGRITY: PASS")
PY
