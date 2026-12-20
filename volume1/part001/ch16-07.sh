# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 16: Installing on LXC 109 (postgresql)
# Section: 16.6 Setting the Manager Address
# Run on: the Proxmox host (root@pve)
# Script 7 of chapter 16 in this part

pct exec 109 -- bash -c '
set -e

CONF=/var/ossec/etc/ossec.conf
BACKUP="${CONF}.backup-before-manager"

cp -a "$CONF" "$BACKUP"

sed -i \
  "s|<address>.*</address>|<address>192.168.0.220</address>|" \
  "$CONF"

echo "===== MANAGER CONFIGURATION ====="
sed -n "/<client>/,/<\/client>/p" "$CONF"

echo "===== BACKUP ====="
ls -lh "$BACKUP"
'
