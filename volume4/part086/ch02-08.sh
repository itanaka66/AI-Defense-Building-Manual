# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 2: The Scheduled CLI and Timer
# Section: 2.4 Enabling the Timer
# Run on: VM 230
# Script 8 of chapter 2 in this part

sleep 3

echo "===== DEPENDENCY MONITOR SERVICE ====="
systemctl show ai-defense-dependency-monitor.service \
  -p ActiveState -p SubState -p Result -p ExecMainCode -p ExecMainStatus

echo
echo "===== DEPENDENCY MONITOR LOG ====="
journalctl -u ai-defense-dependency-monitor.service \
  -n 15 --no-pager -o cat \
  | grep -E 'DEPENDENCY_MONITOR=|DATABASE:|OLLAMA:|WAZUH_RELAY:|ERROR_TYPE=' \
  | tail -10

echo
echo "===== TIMER NEXT RUN ====="
systemctl list-timers ai-defense-dependency-monitor.timer --no-pager

echo
echo "===== EXISTING MONITORS ====="
systemctl is-active ai-defense-execution-timeout.timer
systemctl is-active ai-defense-fss-verify.timer
