# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 121 — Chapter 3: Initializing the Execution Verification Table
# Section: 3.1 Fixing It
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the newline specification of the SQL split function line by line
# Changes: yes (only 1 line of the shadow's execution_verification.py; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/execution_verification.py")
lines = path.read_text().splitlines()

matches = [
    i for i, line in enumerate(lines)
    if "buffer +=" in line
]

if len(matches) != 1:
    raise SystemExit(f"Expected one buffer append line, found {len(matches)}")

lines[matches[0]] = '        buffer += line + "\\n"'
path.write_text("\n".join(lines) + "\n")

print("UPDATED_LINE:", repr(lines[matches[0]]))
PY

sed -n '68,76p' app/services/execution_verification.py
