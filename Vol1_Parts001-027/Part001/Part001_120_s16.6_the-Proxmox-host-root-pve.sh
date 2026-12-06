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
