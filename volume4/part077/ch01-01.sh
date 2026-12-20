# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 77 — Chapter 1: Checking the Running API
# Section: 1.1 The Process and the Source
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. SERVICE PROCESS STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts -p ExecMainStartTimestamp

echo
echo "===== 2. UVICORN PROCESS START TIMES ====="
ps -eo pid,ppid,lstart,comm,args \
  | awk 'NR==1 || /uvicorn/ {print}' \
  | sed -E 's/(--[^ ]*(token|password|secret)[^ ]*)=[^ ]+/\1=[REDACTED]/Ig'

echo
echo "===== 3. APPROVAL ROUTE SOURCE REGISTRATION ====="
grep -n -E 'approvals_router|include_router' app/main.py

echo
echo "===== 4. APPROVAL ROUTE DEFINITIONS ====="
grep -n -E '@router\.(post|get)|prefix=|require_scope' app/api/approvals.py

echo
echo "===== 5. SOURCE FILE MODIFICATION TIMES ====="
stat -c '%n | modified=%y | owner=%U:%G | mode=%a' \
  app/main.py app/api/approvals.py app/services/action_approval.py

echo
echo "===== 6. LISTENING SOCKET ====="
ss -ltnp '( sport = :8000 )'

echo
echo "READ_ONLY_RUNTIME_DISCOVERY_COMPLETE"
