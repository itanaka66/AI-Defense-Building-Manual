# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 105 — Chapter 2: Judging Independence by Principal ID
# Section: 2.3 Mapping to HTTP 403
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/api/execution_verifications.py only
# Purpose: correctly map rejection of self-verification by principal ID to HTTP 403
# Changes: 1 shadow source file. A backup is created before changes. No production changes

set -e
cd /var/tmp/ai-defense-manager-shadow

FILE="app/api/execution_verifications.py"
cp -a "$FILE" "$FILE.bak-principal-independence"

 /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/api/execution_verifications.py")
source = path.read_text()

old = 'if message == "Executor cannot verify their own execution":'
new = 'if message == "Executor principal cannot verify their own execution":'

if source.count(old) != 1:
    raise SystemExit("HTTP_403_MAPPING_MATCH_COUNT_INVALID")

path.write_text(source.replace(old, new))
print("VERIFICATION_API_403_MAPPING_UPDATED")
PY

echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile "$FILE"

echo "===== UPDATED ERROR MAPPING ====="
grep -n -B2 -A4 'Executor principal cannot verify' "$FILE"
