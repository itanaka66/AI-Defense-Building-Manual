# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 54 — Chapter 4: Checking Permissions and Restarting
# Section: 4.4 Checking the Startup
# Run on: VM 230
# Script 4 of chapter 4 in this part

echo "===== VM230: AI DEFENSE MANAGER STARTUP FAILURE DIAGNOSTICS ====="

echo
echo "--- Full service status ---"
systemctl status ai-defense-manager.service --no-pager -l

echo
echo "--- Recent service journal ---"
journalctl -u ai-defense-manager.service \
  --since "-15 minutes" --no-pager -n 120

echo
echo "--- Process details ---"
ps -o pid,ppid,user,group,stat,lstart,args -p 1469

echo
echo "--- Listening sockets ---"
ss -lntp

echo
echo "--- Service unit ---"
systemctl cat ai-defense-manager.service

echo
echo "--- Recent application errors ---"
journalctl -u ai-defense-manager.service \
  --since "-15 minutes" --no-pager |
  grep -iE 'error|exception|traceback|failed|permission|import|uvicorn|startup|shutdown' |
  tail -80

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "LIVE_WAZUH_ACCESSED=NO"
