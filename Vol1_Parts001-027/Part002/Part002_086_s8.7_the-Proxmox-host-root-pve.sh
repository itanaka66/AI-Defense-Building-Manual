pct exec 109 -- bash -c '
BACKUP="/usr/local/sbin/postgresql-wazuh-filter.py.backup-before-ip-$(date +%Y%m%d-%H%M%S)"
cp -a /usr/local/sbin/postgresql-wazuh-filter.py "$BACKUP"
echo "===== BACKUP CREATED ====="
stat -c "%U:%G %a %n" "$BACKUP"
echo
echo "===== CURRENT PRODUCTION FILTER ====="
stat -c "%U:%G %a %s bytes %n" /usr/local/sbin/postgresql-wazuh-filter.py
'
