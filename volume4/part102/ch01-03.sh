# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 102 — Chapter 1: The verify Scope and Authentication
# Section: 1.2 Authentication Dedicated to the Verification API
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/core/api_auth.py only
# Purpose: fix the literal \n at the end into a real newline
# Changes: 1 shadow source file

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/core/api_auth.py")
data = path.read_bytes()

if not data.endswith(b"\\n"):
    raise SystemExit("ABORT: expected literal backslash-n not found")

fixed = data[:-2] + b"\n"
path.write_bytes(fixed)

print("TRAILING_LITERAL_FIXED")
print("FINAL_BYTES:", repr(fixed[-40:]))
PY

echo
echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile app/core/api_auth.py
echo "SYNTAX_OK"

echo
echo "===== IMPORT CHECK ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.core.api_auth import require_scope, require_verifier
print("REQUIRE_SCOPE:", callable(require_scope))
print("REQUIRE_VERIFIER:", callable(require_verifier))
PY
