pct exec 109 -- bash -c '
BACKUP="/var/ossec/etc/ossec.conf.backup-$(date +%Y%m%d-%H%M%S)"
cp -a /var/ossec/etc/ossec.conf "$BACKUP"
echo "Backup created: $BACKUP"
'
