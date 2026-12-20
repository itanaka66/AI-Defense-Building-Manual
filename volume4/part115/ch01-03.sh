# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 1: The Mock Execution Adapter
# Section: 1.2 Adding the Type Check
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add type validation of action_type
# Changes: shadow adapter only. No changes to production

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/services/mock_execution_adapter.py")
text = p.read_text()

old = '    if action_type not in SUPPORTED_ACTIONS:\n'
new = '    if not isinstance(action_type, str) or action_type not in SUPPORTED_ACTIONS:\n'

assert text.count(old) == 1
p.write_text(text.replace(old, new, 1))
print("ACTION_TYPE_VALIDATION_ADDED")
PY
