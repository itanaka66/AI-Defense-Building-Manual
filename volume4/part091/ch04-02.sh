# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 4: Adding the Notification Option to the Monitoring CLI
# Section: 4.1 The Current Monitoring Service
# Run on: VM 230
# Script 2 of chapter 4 in this part

echo "===== ACTIVE TIMER UNIT ====="
systemctl cat ai-defense-dependency-monitor.timer

echo
echo "===== ACTIVE SERVICE UNIT ====="
systemctl cat ai-defense-dependency-monitor.service

echo
echo "===== TIMER STATUS ====="
systemctl status ai-defense-dependency-monitor.timer --no-pager -l

echo
echo "===== SERVICE STATUS ====="
systemctl status ai-defense-dependency-monitor.service --no-pager -l | head -35

echo
echo "===== SERVICE EXECUTION PROPERTIES ====="
systemctl show ai-defense-dependency-monitor.service \
  -p User -p Group -p ExecStart -p EnvironmentFiles \
  -p WorkingDirectory -p FragmentPath -p DropInPaths

echo
echo "===== TIMER EXECUTION PROPERTIES ====="
systemctl show ai-defense-dependency-monitor.timer \
  -p OnCalendar -p OnBootSec -p OnUnitActiveSec \
  -p Persistent -p Unit -p ActiveState
