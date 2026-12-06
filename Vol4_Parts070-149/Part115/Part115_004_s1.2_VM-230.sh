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
