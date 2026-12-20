# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 10: Sorting Out the Cause of the Restart Loop
# Section: 10.3 Checking the Runtime Environment
# Run on: security-core VM 220 (root)
# Script 5 of chapter 10 in this part

echo "=== PYTHON VERSION ==="
python3 --version

echo
echo "=== COLLECTOR IMPORTS AND CONFIGURATION ==="
nl -ba /usr/local/lib/wazuh-collector/collector.py \
  | sed -n '1,120p'

echo
echo "=== SYSTEMD VERSION ==="
systemd --version | head -n 2

echo
echo "=== PRODUCTION SERVICE STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p NRestarts
