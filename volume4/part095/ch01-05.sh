# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 1: Examining the Running API
# Section: 1.2 Start Time and Update Times
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== PROCESS START ====="
ps -p 724 -o pid,lstart,etime

echo
echo "===== SOURCE FILE TIMESTAMPS ====="
stat -c '%n | modified=%y | size=%s' \
  app/main.py \
  app/api/analysis.py \
  app/api/wazuh.py \
  app/agents/security_analysis_orchestrator.py \
  app/schemas/security_analysis_response.py \
  app/agents/security_report.py \
  app/schemas/security_report.py

echo
echo "===== SERVICE START ====="
systemctl show ai-defense-manager.service \
  -p ExecMainStartTimestamp -p ActiveEnterTimestamp
