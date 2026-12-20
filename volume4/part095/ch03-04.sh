# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 3: Checks Before Putting It into Production
# Section: 3.2 Files Changed After Startup
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager

PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"

echo "===== RUNNING PROCESS ====="
ps -p "$PID" -o pid,lstart,etime,args

echo
echo "===== SERVICE START TIME ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p MainPID -p ExecMainStartTimestamp

echo
echo "===== PYTHON FILES MODIFIED AFTER PROCESS START ====="
find app -type f -name '*.py' \
  -newermt '2026-11-27 10:49:22 UTC' \
  -printf '%TY-%Tm-%Td %TH:%TM:%TS %p\n' \
  | sort

echo
echo "===== FIFTH AGENT SOURCE FILES ====="
stat -c '%y %s %n' \
  app/agents/security_report.py \
  app/schemas/security_report.py \
  app/agents/security_analysis_orchestrator.py \
  app/schemas/security_analysis_response.py
