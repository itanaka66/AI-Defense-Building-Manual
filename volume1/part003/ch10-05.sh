# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 10: Running It as a systemd Service
# Section: 10.3 Starting It Manually
# Run on: security-core VM 220 (root)
# Script 5 of chapter 10 in this part

systemctl daemon-reload

systemctl start wazuh-collector.service

echo "===== SERVICE STATUS ====="
systemctl status wazuh-collector.service --no-pager -l

echo
echo "===== RECENT JOURNAL ====="
journalctl -u wazuh-collector.service -n 30 --no-pager
