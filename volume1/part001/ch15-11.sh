# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 15: Installing on LXC 105 (lxc-grafana)
# Section: 15.11 Checking Monitoring and Memory
# Run on: the Proxmox host (root@pve)
# Script 11 of chapter 15 in this part

pct exec 105 -- bash -c '
echo "===== WAZUH AGENT MEMORY ====="
ps -o pid,rss,comm -C wazuh-agentd,wazuh-syscheckd,wazuh-logcollector,wazuh-modulesd

echo "===== AGENT LOG ====="
tail -n 30 /var/ossec/logs/ossec.log

echo "===== GRAFANA STATUS ====="
systemctl is-active grafana-server
'
