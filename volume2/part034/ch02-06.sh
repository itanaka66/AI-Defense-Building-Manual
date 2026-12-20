# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 2: A Script That Writes Out the Wazuh Platform's Numbers
# Section: 2.3 Service and Timer
# Run on: VM 220
# Script 6 of chapter 2 in this part

systemctl daemon-reload
systemctl enable --now wazuh-platform-metrics.timer

echo "===== TIMER STATE ====="
systemctl is-active wazuh-platform-metrics.timer
systemctl is-enabled wazuh-platform-metrics.timer

echo "===== TIMER SCHEDULE ====="
systemctl list-timers wazuh-platform-metrics.timer --no-pager
