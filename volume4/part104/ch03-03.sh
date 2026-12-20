# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 104 — Chapter 3: Retrieving the Principal ID in Authentication
# Section: 3.2 The Authentication Dependency
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: end of shadow app/core/api_auth.py only
# Purpose: remove the literal string at the end and repair the syntax
# Changes: 1 shadow source file. No DB changes

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/core/api_auth.py")
data = path.read_bytes()

if not data.endswith(b"\\n"):
    raise SystemExit("EXPECTED_LITERAL_BACKSLASH_N_NOT_FOUND")

path.write_bytes(data[:-2] + b"\n")
print("TRAILING_LITERAL_REMOVED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/core/api_auth.py

PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_auth -v

echo "AUTH_REPAIR_AND_TESTS=PASS"
