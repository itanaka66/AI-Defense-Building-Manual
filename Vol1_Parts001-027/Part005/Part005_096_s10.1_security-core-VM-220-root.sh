set -e

PROD=/usr/local/lib/wazuh-collector/collector.py
CANDIDATE=/usr/local/lib/wazuh-collector/collector.py.candidate
NEW=/usr/local/lib/wazuh-collector/collector.py.new
BACKUP=/usr/local/lib/wazuh-collector/collector.py.backup-before-fail-closed-20261119

echo "=== PRECHECK ==="

test "$(sha256sum "$PROD" | awk '{print $1}')" = \
  "d404f10ac8aea659a227665e617b2cb9c996b7b989f42dc4a3b8abd648a0796b"

test "$(systemctl is-active wazuh-collector.service)" = "inactive"

test ! -e "$BACKUP"

echo "PASS: production hash verified"
echo "PASS: collector service is inactive"

echo
echo "=== PRESERVE CURRENT PRODUCTION ==="

cp -a "$PROD" "$BACKUP"

echo "=== INSTALL NEW VERSION ==="

install -o root -g root -m 755 "$CANDIDATE" "$NEW"
cmp "$CANDIDATE" "$NEW"
mv -f "$NEW" "$PROD"

echo
echo "=== VERIFY DEPLOYMENT ==="

sha256sum "$PROD" "$BACKUP"

stat -c '%n | %U:%G | %a | %s bytes' "$PROD" "$BACKUP"

echo "PASS: atomic deployment completed"
