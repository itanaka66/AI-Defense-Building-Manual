# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 7: Obtaining the Source IP and Prototyping an IP-Aware Filter
# Section: 7.4 Checking and Backing Up the Existing Filter
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 7 in this part

pct exec 109 -- bash -c '
echo "===== FILTER SCRIPT ====="
sed -n "1,240p" /usr/local/sbin/postgresql-wazuh-filter.py

echo
echo "===== FILTER SERVICE ====="
systemctl is-active postgresql-wazuh-filter.service

echo
echo "===== FILTER OUTPUT PERMISSIONS ====="
stat -c "%U:%G %a %n" \
  /var/log/postgresql-wazuh \
  /var/log/postgresql-wazuh/events.log
'
