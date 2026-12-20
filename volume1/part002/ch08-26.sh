# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.7 Creating the Integrated Filter and Switching Production to It
# Run on: the Proxmox host (root@pve)
# Script 26 of chapter 8 in this part

pct exec 109 -- bash -c '
set -e

PROD=/usr/local/sbin/postgresql-wazuh-filter.py
NEW=/usr/local/sbin/postgresql-wazuh-filter.py.new
BACKUP="${PROD}.backup-before-ip-deploy-$(date +%Y%m%d-%H%M%S)"

echo "===== CREATE BACKUP ====="
cp -a "$PROD" "$BACKUP"
stat -c "%U:%G %a %s %n" "$BACKUP"

echo
echo "===== STAGE INTEGRATED FILTER ====="
install -o root -g root -m 750 \
  /tmp/postgresql-wazuh-filter-integrated.py "$NEW"

python3 -m py_compile "$NEW"

echo
echo "===== VERIFY CHECKSUMS ====="
sha256sum /tmp/postgresql-wazuh-filter-integrated.py "$NEW"

echo
echo "===== VERIFY STAGED FILE ====="
stat -c "%U:%G %a %s %n" "$NEW"

echo
echo "===== SERVICE STILL RUNNING ====="
systemctl is-active postgresql-wazuh-filter.service
'
