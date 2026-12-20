# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 40 — Chapter 2: Checking the Script and Registering the Units
# Section: 2.5 Checking What Was Registered
# Run on: pve
# Script 5 of chapter 2 in this part

echo "===== SERVICE UNIT ====="
systemctl cat pg-logical-backup.service

echo
echo "===== TIMER UNIT ====="
systemctl cat pg-logical-backup.timer

echo
echo "===== TIMER STATUS ====="
systemctl status pg-logical-backup.timer --no-pager

echo
echo "===== TIMER LIST ====="
systemctl list-timers --all pg-logical-backup.timer

echo
echo "===== SERVICE EXECUTION STATE ====="
systemctl show pg-logical-backup.service \
  -p ActiveState -p SubState -p Result -p ExecMainStartTimestamp
