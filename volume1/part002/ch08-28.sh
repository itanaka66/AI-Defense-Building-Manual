# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.7 Creating the Integrated Filter and Switching Production to It
# Run on: the Proxmox host (root@pve)
# Script 28 of chapter 8 in this part

pct exec 109 -- bash -c '
echo "===== FILTER SERVICE ====="
systemctl is-active postgresql-wazuh-filter.service

echo
echo "===== FILTER PROCESS ====="
ps -eo pid,etime,rss,args | grep "[p]ostgresql-wazuh-filter.py"

echo
echo "===== SANITIZED EVENTS ====="
tail -n 15 /var/log/postgresql-wazuh/events.log

echo
echo "===== OUTPUT PERMISSIONS ====="
stat -c "%U:%G %a %s bytes %n" /var/log/postgresql-wazuh/events.log
'
