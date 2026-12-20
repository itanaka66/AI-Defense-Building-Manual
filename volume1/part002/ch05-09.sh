# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 5: Detection Rules on the Manager Side
# Section: 5.9 Checking the Agent Connection
# Run on: the Proxmox host (root@pve)
# Script 9 of chapter 5 in this part

echo "===== POSTGRESQL AGENT LOG ====="
pct exec 109 -- bash -c '
tail -n 35 /var/ossec/logs/ossec.log
'

echo
echo "===== MANAGER AGENT STATUS ====="
qm guest exec 220 -- /var/ossec/bin/agent_control -lc
