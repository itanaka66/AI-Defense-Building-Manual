# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 2: Preparing the Filter
# Section: 2.2 Checking the User the Wazuh Agent Runs As
# Run on: the Proxmox host (root@pve)
# Script 2 of chapter 2 in this part

pct exec 109 -- bash -c '
echo "===== WAZUH SERVICE USER ====="
systemctl show wazuh-agent -p User -p Group

echo "===== WAZUH ACCOUNT ====="
getent passwd wazuh || true
id wazuh 2>/dev/null || true

echo "===== AGENT PROCESS ====="
ps -eo user,group,pid,comm | grep -E "wazuh-logcollector|wazuh-agentd" | grep -v grep
'
