# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 1: Investigating the Current State
# Section: 1.2 The Manager's Daemons and Ports
# Run on: VM 220
# Script 2 of chapter 1 in this part

echo "===== WAZUH MANAGER INTERNAL STATUS ====="
/var/ossec/bin/wazuh-control status

echo "===== SERVICE DETAILS ====="
for s in wazuh-manager wazuh-indexer wazuh-dashboard filebeat; do
  echo "--- $s ---"
  systemctl show "$s" \
    -p ActiveState -p SubState -p MainPID -p ExecMainStatus
done

echo "===== LISTENING PORTS ====="
ss -lntp | grep -E ':(443|55000|5601|9200|9300|1514|1515|514|55000)\b'
