# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 2: Preparing the Filter
# Section: 2.2 Checking the User the Wazuh Agent Runs As
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 2 in this part

pct exec 109 -- bash -c '
echo "===== WAZUH AGENT STATUS ====="
systemctl status wazuh-agent --no-pager -l

echo "===== WAZUH PROCESSES ====="
pgrep -a -f "wazuh|ossec" || true

echo "===== WAZUH GROUP MEMBERSHIP ====="
getent group wazuh
'
