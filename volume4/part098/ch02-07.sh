# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 2: Going Through the Real Orchestrator
# Section: 2.3 The DB After the Test
# Run on: VM 230
# Script 7 of chapter 2 in this part

set -e

SHADOW_DB=/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db
PROD_DB=/opt/ai-defense-manager/data/ai-defense.db

echo "===== SHADOW DATABASE ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python - "$SHADOW_DB" <<'PY'
import sqlite3
import sys

db = sys.argv[1]
con = sqlite3.connect(f"file:{db}?mode=ro", uri=True)

print("INTEGRITY:", con.execute("PRAGMA integrity_check").fetchone()[0])
print("FOREIGN_KEY_VIOLATIONS:",
      len(con.execute("PRAGMA foreign_key_check").fetchall()))

for table in (
    "analysis_runs",
    "analysis_evidence",
    "api_tokens",
    "audit_logs",
):
    count = con.execute(f'SELECT COUNT(*) FROM "{table}"').fetchone()[0]
    print(f"ROWS_{table}:", count)

con.close()
PY

echo
echo "===== PRODUCTION DATABASE (READ ONLY) ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python - "$PROD_DB" <<'PY'
import sqlite3
import sys

con = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
print("INTEGRITY:", con.execute("PRAGMA integrity_check").fetchone()[0])
print("FOREIGN_KEY_VIOLATIONS:",
      len(con.execute("PRAGMA foreign_key_check").fetchall()))
print("ANALYSIS_RUNS:",
      con.execute("SELECT COUNT(*) FROM analysis_runs").fetchone()[0])
con.close()
PY

echo
echo "===== PRODUCTION HEALTH ====="
curl -sS --max-time 3 http://127.0.0.1:8000/health
echo

echo
echo "===== SHADOW HEALTH ====="
curl -sS --max-time 3 http://127.0.0.1:8001/health
echo
