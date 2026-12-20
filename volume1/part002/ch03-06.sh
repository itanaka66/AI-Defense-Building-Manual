# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 3: Creating the Filter and Running It as a Service
# Section: 3.7 Starting the Service
# Run on: the Proxmox host (root@pve)
# Script 6 of chapter 3 in this part

pct exec 109 -- bash -c '
systemctl enable --now postgresql-wazuh-filter.service

echo "===== SERVICE STATUS ====="
systemctl status postgresql-wazuh-filter.service --no-pager -l

echo "===== FILTER OUTPUT ====="
ls -l /var/log/postgresql-wazuh/events.log

echo "===== RECENT SERVICE LOG ====="
journalctl -u postgresql-wazuh-filter.service -n 10 --no-pager
'
