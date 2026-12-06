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
