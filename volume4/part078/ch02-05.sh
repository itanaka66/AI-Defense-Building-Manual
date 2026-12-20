# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 78 — Chapter 2: Integration Tests for the Approval API
# Section: 2.4 Final Checks Before Deployment
# Run on: VM 230
# Script 5 of chapter 2 in this part

set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. APPROVAL ROUTER SOURCE CHECK ====="
grep -nE 'APIRouter|@router.post|require_scope|approve|reject' \
  app/api/approvals.py

echo
echo "===== 2. ROUTER REGISTRATION ====="
grep -nE 'approvals_router|include_router' app/main.py

echo
echo "===== 3. IN-MEMORY PYTHON SYNTAX CHECK ====="
./venv/bin/python - <<'PY'
from pathlib import Path

files = [
    "app/main.py",
    "app/api/approvals.py",
    "app/services/action_approval.py",
    "app/services/analysis_history.py",
    "app/services/api_tokens.py",
]

for name in files:
    path = Path(name)
    compile(path.read_text(), str(path), "exec")
    print(f"SYNTAX_PASS={name}")
print("SYNTAX_RESULT=PASS")
PY

echo
echo "===== 4. APPROVAL TOKEN FILE METADATA ONLY ====="
TOKEN_FILE=/root/.local/share/ai-defense-manager/tokens/approval-token-20261127.txt
if [ -f "$TOKEN_FILE" ]; then
    stat -c 'OWNER=%U:%G MODE=%a SIZE=%s bytes TYPE=%F' "$TOKEN_FILE"
    if [ "$(stat -c '%a' "$TOKEN_FILE")" = "600" ] &&
       [ "$(stat -c '%U:%G' "$TOKEN_FILE")" = "root:root" ]; then
        echo "TOKEN_FILE_PERMISSIONS=PASS"
    else
        echo "TOKEN_FILE_PERMISSIONS=CHECK_REQUIRED"
    fi
else
    echo "TOKEN_FILE=MISSING"
fi

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts -p ExecMainStartTimestamp

echo
echo "===== 6. API LISTENER ====="
ss -lntp '( sport = :8000 )' | sed -E 's/(users:\(\("python3",pid=)[0-9]+/\1[PID]/g'
