# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 122 — Chapter 1: Initializing analysis_history
# Section: 1.1 A Helper That Runs the Schema Statement by Statement
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: switch SCHEMA execution to the added helper
# Changes: yes (only the shadow's analysis_history.py; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/analysis_history.py")
source = path.read_text()

old = "        conn.executescript(SCHEMA)\n"
new = "        _execute_schema_statements(conn, SCHEMA)\n"

if source.count(old) != 1:
    raise SystemExit("EXPECTED_EXECUTESCRIPT_NOT_UNIQUE: no changes made")

path.write_text(source.replace(old, new, 1))
print("SCHEMA_EXECUTION_REPLACED")
PY

sed -n '125,175p' app/services/analysis_history.py
