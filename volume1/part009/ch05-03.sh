# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 5: Checking That the SOC Platform Is Running
# Section: 5.2 Wazuh Services
# Run on: security-core VM 220 (root)
# Script 3 of chapter 5 in this part

echo "=== WAZUH SERVICES ==="
systemctl --no-pager --type=service --state=running \
  | grep -i wazuh || true

echo
echo "=== WAZUH RELATED LISTENING PORTS ==="
ss -lntp \
  | grep -E ':(55000|55001|1514|1515|514|9200|9100)\b' \
  || true

echo
echo "=== WAZUH MANAGER STATUS ==="
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p MainPID -p ExecMainStatus

echo
echo "=== COLLECTOR STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts
