# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 3: Creating the Filter and Running It as a Service
# Section: 3.9 Restarting the Service
# Run on: the Proxmox host (root@pve)
# Script 8 of chapter 3 in this part

pct exec 109 -- bash -c '
systemctl restart postgresql-wazuh-filter.service

echo "===== SERVICE STATUS ====="
systemctl is-active postgresql-wazuh-filter.service

echo "===== SERVICE DETAILS ====="
systemctl status postgresql-wazuh-filter.service --no-pager -l

echo "===== OUTPUT FILE ====="
ls -l /var/log/postgresql-wazuh/events.log
'
