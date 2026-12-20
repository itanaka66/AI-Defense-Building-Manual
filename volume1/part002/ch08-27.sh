# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.7 Creating the Integrated Filter and Switching Production to It
# Run on: the Proxmox host (root@pve)
# Script 27 of chapter 8 in this part

pct exec 109 -- bash -c '
set -e

PROD=/usr/local/sbin/postgresql-wazuh-filter.py
NEW=/usr/local/sbin/postgresql-wazuh-filter.py.new
BACKUP=/usr/local/sbin/postgresql-wazuh-filter.py.backup-before-ip-deploy-20261118-162149

echo "===== FINAL CHECK ====="
test -f "$NEW"
test -f "$BACKUP"
python3 -m py_compile "$NEW"

echo
echo "===== ATOMIC DEPLOYMENT ====="
mv -f "$NEW" "$PROD"

echo
echo "===== RESTART FILTER SERVICE ====="
if ! systemctl restart postgresql-wazuh-filter.service; then
    echo "RESTART FAILED - ROLLING BACK"
    cp -a "$BACKUP" "$PROD"
    systemctl restart postgresql-wazuh-filter.service || true
    exit 1
fi

echo
echo "===== SERVICE STATUS ====="
systemctl is-active postgresql-wazuh-filter.service
systemctl status postgresql-wazuh-filter.service --no-pager -l

echo
echo "===== DEPLOYED FILE ====="
stat -c "%U:%G %a %s bytes %n" "$PROD"
sha256sum "$PROD"

echo
echo "===== RECENT SERVICE LOG ====="
journalctl -u postgresql-wazuh-filter.service -n 15 --no-pager

echo
echo "DEPLOYMENT CHECK COMPLETE"
'
