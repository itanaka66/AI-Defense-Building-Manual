# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.7 Creating the Integrated Filter and Switching Production to It
# Run on: the Proxmox host (root@pve)
# Script 25 of chapter 8 in this part

pct exec 109 -- bash -c '
echo "===== SERVICE STATUS ====="
systemctl status postgresql-wazuh-filter.service --no-pager

echo
echo "===== SERVICE DEFINITION ====="
systemctl cat postgresql-wazuh-filter.service

echo
echo "===== OUTPUT FILE ====="
stat -c "%U:%G %a %s bytes %n" /var/log/postgresql-wazuh/events.log
'
