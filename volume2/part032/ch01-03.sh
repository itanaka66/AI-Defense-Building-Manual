# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 32 — Chapter 1: Confirming the Actual Switch
# Section: 1.3 The Collector's Read Position
# Run on: VM 220
# Script 3 of chapter 1 in this part

echo "===== COLLECTOR SERVICE ====="
systemctl show wazuh-collector.service -p MainPID -p NRestarts -p ActiveState -p SubState

echo "===== COLLECTOR STATE ====="
python3 -c 'import json; p="/var/lib/wazuh-collector/state.json"; s=json.load(open(p)); print("STATE_INODE:",s.get("inode")); print("STATE_OFFSET:",s.get("offset"))'

echo "===== CURRENT FILE ====="
stat -c 'CURRENT_INODE=%i CURRENT_SIZE=%s' /var/ossec/logs/alerts/alerts.json
