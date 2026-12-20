# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.7 Creating the Integrated Filter and Switching Production to It
# Run on: the Proxmox host (root@pve)
# Script 19 of chapter 8 in this part

pct exec 109 -- bash -c '
BACKUP="/usr/local/sbin/postgresql-wazuh-filter.py.backup-before-ip-$(date +%Y%m%d-%H%M%S)"
cp -a /usr/local/sbin/postgresql-wazuh-filter.py "$BACKUP"
echo "===== BACKUP CREATED ====="
stat -c "%U:%G %a %n" "$BACKUP"
echo
echo "===== CURRENT PRODUCTION FILTER ====="
stat -c "%U:%G %a %s bytes %n" /usr/local/sbin/postgresql-wazuh-filter.py
'
