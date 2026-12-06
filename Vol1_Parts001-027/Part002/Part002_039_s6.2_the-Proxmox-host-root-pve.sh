qm guest exec 220 -- bash -c '
BACKUP="/var/ossec/etc/rules/local_rules.xml.backup-auth-correlation-$(date +%Y%m%d-%H%M%S)"
cp -a /var/ossec/etc/rules/local_rules.xml "$BACKUP"
echo "===== BACKUP CREATED ====="
ls -l "$BACKUP"
'
