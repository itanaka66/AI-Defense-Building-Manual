# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 1: The Production and Shadow Processes
# Run on: VM 230
# Script 1 of chapter 1 in this part

set -e

PID=724

echo "===== PROCESS ====="
ps -p "$PID" -o pid,user,lstart,etime,args

echo
echo "===== PROCESS STATUS ====="
grep -E '^(Name|State|Threads|VmRSS):' "/proc/$PID/status"

echo
echo "===== LOADED PYTHON MODULES ====="
grep -E '/opt/ai-defense-manager/app/(agents|schemas)/' \
  "/proc/$PID/maps" |
  awk '{print $NF}' |
  sort -u |
  head -80

echo
echo "===== NEW AGENT SOURCE FILES ====="
stat -c '%n | modified=%y | size=%s' \
  /opt/ai-defense-manager/app/agents/security_report.py \
  /opt/ai-defense-manager/app/schemas/security_report.py

echo
echo "===== PRODUCTION HEALTH ====="
curl -sS --max-time 3 http://127.0.0.1:8000/health
echo
