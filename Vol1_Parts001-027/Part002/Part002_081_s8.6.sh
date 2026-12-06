pct exec 109 -- bash -c '
set -e

CONF=/etc/postgresql/17/main/conf.d/99-wazuh-connection-logging.conf

printf "%s\n" \
  "# Wazuh PostgreSQL connection source IP collection" \
  "log_connections = on" \
  > "$CONF"

chown postgres:postgres "$CONF"
chmod 640 "$CONF"

echo "===== CREATED CONFIG ====="
stat -c "%U:%G %a %s bytes %n" "$CONF"
cat "$CONF"
'
