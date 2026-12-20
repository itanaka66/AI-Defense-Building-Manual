# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 110 — Chapter 2: The CLI Help
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: make the shadow CLI's scope description match the service definition
# Changes: one help string in shadow app/cli/api_tokens.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/cli/api_tokens.py")
source = path.read_text(encoding="utf-8")
old = 'help="Comma-separated scopes: read,analyze,approve,recovery,verify",'
new = 'help="Comma-separated scopes: read,analyze,approve,recovery,verify,execute",'

if source.count(old) != 1:
    raise SystemExit("ABORT: expected exactly one help string")

path.write_text(source.replace(old, new), encoding="utf-8")
print("CLI_SCOPE_HELP_UPDATED")
PY
