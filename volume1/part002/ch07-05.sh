# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 7: Obtaining the Source IP and Prototyping an IP-Aware Filter
# Section: 7.4 Checking and Backing Up the Existing Filter
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 7 in this part

pct exec 109 -- bash -c '
set -e

BACKUP="/usr/local/sbin/postgresql-wazuh-filter.py.backup-ip-$(date +%Y%m%d-%H%M%S)"

cp -a /usr/local/sbin/postgresql-wazuh-filter.py "$BACKUP"

echo "===== BACKUP CREATED ====="
stat -c "%U:%G %a %n" "$BACKUP"

echo
echo "===== ORIGINAL SCRIPT CHECKSUM ====="
sha256sum /usr/local/sbin/postgresql-wazuh-filter.py "$BACKUP"
'
