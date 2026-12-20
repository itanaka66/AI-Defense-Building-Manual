# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 4: A Dedicated Access Rule and Enabling Login
# Section: 4.2 Backing Up pg_hba.conf
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 4 in this part

pct exec 109 -- bash -c '
set -e

FILE=/etc/postgresql/17/main/pg_hba.conf
BACKUP="${FILE}.backup-wazuh-$(date +%Y%m%d-%H%M%S)"

cp -a "$FILE" "$BACKUP"

echo "===== BACKUP CREATED ====="
stat -c "%U:%G %a %s %n" "$BACKUP"

echo
echo "===== SHA256 ====="
sha256sum "$FILE" "$BACKUP"
'
