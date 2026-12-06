qm guest exec 220 -- bash -c '
set -e

BACKUP="/var/ossec/etc/rules/local_rules.xml.backup-ip-$(date +%Y%m%d-%H%M%S)"

cp -a /var/ossec/etc/rules/local_rules.xml "$BACKUP"

echo "===== BACKUP ====="
stat -c "%U:%G %a %n" "$BACKUP"

echo
echo "===== CHECKSUM ====="
sha256sum \
  /var/ossec/etc/rules/local_rules.xml \
  "$BACKUP"
'
