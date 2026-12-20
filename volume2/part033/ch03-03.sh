# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 3: Running It Every 15 Seconds
# Section: 3.3 Enabling It
# Run on: VM 220
# Script 3 of chapter 3 in this part

systemctl daemon-reload
systemctl enable --now wazuh-collector-metrics.timer
echo "ENABLE_EXIT=$?"
echo "===== TIMER STATUS ====="
systemctl status wazuh-collector-metrics.timer --no-pager -l
echo "===== NEXT ACTIVATION ====="
systemctl list-timers wazuh-collector-metrics.timer --no-pager
