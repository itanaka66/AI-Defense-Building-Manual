# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 2: A Script That Writes Out the Wazuh Platform's Numbers
# Section: 2.3 Service and Timer
# Run on: VM 220
# Script 5 of chapter 2 in this part

echo "===== SERVICE UNIT ====="
cat /etc/systemd/system/wazuh-platform-metrics.service

echo "===== TIMER UNIT ====="
cat /etc/systemd/system/wazuh-platform-metrics.timer

echo "===== TIMER UNIT VALIDATION ====="
systemd-analyze verify /etc/systemd/system/wazuh-platform-metrics.timer
echo "TIMER_VERIFY_EXIT=$?"
