# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add a string type check to the common action validation
# Changes: shadow execution_gateway.py only. No changes to production

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/services/execution_gateway.py")
text = p.read_text()

old = '    if action_type not in {"notify", "collect_evidence", "temporary_block_ip"}:\n'
new = '    if not isinstance(action_type, str) or action_type not in {"notify", "collect_evidence", "temporary_block_ip"}:\n'

assert text.count(old) == 1
p.write_text(text.replace(old, new, 1))
print("GATEWAY_ACTION_TYPE_VALIDATION_ADDED")
PY
