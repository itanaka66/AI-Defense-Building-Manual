# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 122 — Chapter 1: Initializing analysis_history
# Section: 1.2 Wrapping It in a Transaction
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: start an explicit write transaction for initialization
# Changes: yes (only the shadow's analysis_history.py; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/analysis_history.py")
source = path.read_text()

old = '        conn.execute("PRAGMA journal_mode = WAL")\n        _execute_schema_statements(conn, SCHEMA)\n'
new = (
    '        conn.execute("PRAGMA journal_mode = WAL")\n'
    '        conn.execute("BEGIN IMMEDIATE")\n'
    '        _execute_schema_statements(conn, SCHEMA)\n'
)

if source.count(old) != 1:
    raise SystemExit("EXPECTED_INITIALIZATION_BLOCK_NOT_UNIQUE: no changes made")

path.write_text(source.replace(old, new, 1))
print("BEGIN_IMMEDIATE_ADDED")
PY

sed -n '135,175p' app/services/analysis_history.py
