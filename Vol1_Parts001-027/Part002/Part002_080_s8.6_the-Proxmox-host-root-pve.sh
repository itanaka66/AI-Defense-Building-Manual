pct exec 109 -- bash -c '
set -e
CONF=/etc/postgresql/17/main/postgresql.conf
BACKUP="${CONF}.backup-before-log-connections-$(date +%Y%m%d-%H%M%S)"

cp -a "$CONF" "$BACKUP"

echo "===== BACKUP ====="
stat -c "%U:%G %a %s %n" "$BACKUP"

echo
echo "===== CONFIG DIRECTORY PERMISSIONS ====="
stat -c "%U:%G %a %n" /etc/postgresql/17/main/conf.d
'
