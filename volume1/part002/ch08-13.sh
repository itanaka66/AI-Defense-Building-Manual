# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.6 Enabling log_connections
# Run on: the Proxmox host (root@pve)
# Script 13 of chapter 8 in this part

pct exec 109 -- bash -c '
set -e
CONF=/etc/postgresql/17/main/postgresql.conf
BACKUP="${CONF}.backup-before-log-connections-$(date +%Y%m%d-%H%M%S)"

cp -a "$CONF" "$BACKUP"

echo "===== BACKUP ====="
stat -c "%U:%G %a %s %n" "$BACKUP"

echo
echo "===== CONFIG DIRECTORY PERMISSIONS ====="
stat -c "%U:%G %a %n" /etc/postgresql/17/main/conf.d
'
