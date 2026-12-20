# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 52 — Chapter 3: Adding import re
# Section: 3.4 Restarting the Relay
# Run on: VM 220
# Script 5 of chapter 3 in this part

echo "===== VM220: RELAY LISTENER DIAGNOSTICS ====="

echo
echo "--- systemd detailed status ---"
systemctl status ai-defense-relay.service --no-pager -l

echo
echo "--- Process state ---"
ps -p 25723 -o pid,ppid,user,group,stat,etime,comm

echo
echo "--- All TCP listeners ---"
ss -lntp

echo
echo "--- Relay process file descriptors (socket metadata only) ---"
find /proc/25723/fd -maxdepth 1 -type l -printf '%f -> %l\n' 2>/dev/null \
  | grep 'socket:' || true

echo
echo "--- Startup journal since 06:50 UTC ---"
journalctl -u ai-defense-relay.service \
  --since "2026-11-23 06:50:00 UTC" \
  --no-pager -o short-iso-precise

echo
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
echo "INDEXER_REQUESTED=NO"
echo "DATABASE_REQUESTED=NO"
echo "OLLAMA_REQUESTED=NO"
