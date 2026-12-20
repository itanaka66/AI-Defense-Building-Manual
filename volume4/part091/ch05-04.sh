# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 5: Creating the Outbox in the Production DB
# Section: 5.3 Adding the Option to the Monitoring Service
# Run on: VM 230
# Script 4 of chapter 5 in this part

echo "===== CURRENT DROP-IN ====="
systemctl cat ai-defense-dependency-monitor.service

echo
echo "===== EFFECTIVE EXECSTART ====="
systemctl show ai-defense-dependency-monitor.service \
  -p ExecStart --no-pager

echo
echo "===== TIMER STATUS (PRESERVE) ====="
systemctl is-active ai-defense-dependency-monitor.timer
systemctl is-enabled ai-defense-dependency-monitor.timer

echo
echo "===== DROP-IN FILE ====="
ls -l /etc/systemd/system/ai-defense-dependency-monitor.service.d/20-history-write.conf
cat /etc/systemd/system/ai-defense-dependency-monitor.service.d/20-history-write.conf
