# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 122 — Chapter 1: Initializing analysis_history
# Section: 1.2 Wrapping It in a Transaction
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add commit and rollback control only inside initialize_database
# Changes: yes (only the shadow's analysis_history.py; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/analysis_history.py")
source = path.read_text()

function_start = source.index("def initialize_database() -> None:\n")
function_end = source.index("\ndef save_analysis(\n", function_start)

section = source[function_start:function_end]

start_marker = '        conn.execute("BEGIN IMMEDIATE")\n'
end_marker = "        initialize_execution_verification_schema(conn)\n"

if section.count(start_marker) != 1 or section.count(end_marker) != 1:
    raise SystemExit("INITIALIZER_MARKER_NOT_UNIQUE: no changes made")

start = section.index(start_marker) + len(start_marker)
end = section.index(end_marker, start) + len(end_marker)

block = section[start:end]
indented = "".join(
    ("    " + line) if line.strip() else line
    for line in block.splitlines(keepends=True)
)

replacement = (
    "        try:\n"
    + indented
    + "            conn.commit()\n"
    + "        except Exception:\n"
    + "            conn.rollback()\n"
    + "            raise\n"
)

section = section[:start] + replacement + section[end:]
path.write_text(source[:function_start] + section + source[function_end:])

print("INITIALIZER_TRANSACTION_CONTROL_ADDED")
PY

sed -n '132,180p' app/services/analysis_history.py
