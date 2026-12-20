# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 3: Fixing the Failure in Monitoring the DB
# Section: 3.4 Checking the Next Scheduled Run
# Run on: VM 230
# Script 7 of chapter 3 in this part

sleep 30

echo "===== POST-CHANGE MONITOR LOG ====="
journalctl -u ai-defense-dependency-monitor.service \
  --since "2026-11-27 11:57:40 UTC" \
  -n 15 --no-pager -o short-iso

echo
echo "===== EXECUTION STATUS ====="
systemctl show ai-defense-dependency-monitor.service \
  -p Result -p ExecMainStatus -p ActiveState

echo
echo "===== TIMER STATUS ====="
systemctl list-timers ai-defense-dependency-monitor.timer --no-pager
