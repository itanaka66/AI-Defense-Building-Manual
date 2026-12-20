# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 4: Monitoring Settings for the Wazuh Agent
# Section: 4.4 Restarting the Wazuh Agent
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 4 in this part

pct exec 109 -- bash -c '
systemctl restart wazuh-agent

echo "===== SERVICE STATUS ====="
systemctl is-active wazuh-agent

echo
echo "===== RECENT AGENT LOG ====="
journalctl -u wazuh-agent -n 20 --no-pager
'
