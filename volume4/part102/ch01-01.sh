# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 102 — Chapter 1: The verify Scope and Authentication
# Section: 1.1 Adding the Scope
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow source only
# Purpose: add the verify scope
# Changes: 2 shadow files. Production source and DB are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

changes = {
    "app/services/api_tokens.py": (
        'ALLOWED_SCOPES = frozenset({"read", "analyze", "approve", "recovery"})',
        'ALLOWED_SCOPES = frozenset({"read", "analyze", "approve", "recovery", "verify"})',
    ),
    "app/cli/api_tokens.py": (
        'help="Comma-separated scopes: read,analyze,approve,recovery",',
        'help="Comma-separated scopes: read,analyze,approve,recovery,verify",',
    ),
}

for filename, (old, new) in changes.items():
    path = Path(filename)
    source = path.read_text()
    if source.count(old) != 1:
        raise SystemExit(f"ABORT: expected text not found exactly once: {filename}")
    backup = path.with_suffix(path.suffix + ".pre-verify-scope")
    backup.write_text(source)
    path.write_text(source.replace(old, new, 1))
    print("UPDATED:", filename)

print("VERIFY_SCOPE_ADDED")
PY

echo
echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/api_tokens.py app/cli/api_tokens.py

echo
echo "===== SCOPE DEFINITION ====="
grep -n 'ALLOWED_SCOPES\|Comma-separated scopes' \
  app/services/api_tokens.py app/cli/api_tokens.py
