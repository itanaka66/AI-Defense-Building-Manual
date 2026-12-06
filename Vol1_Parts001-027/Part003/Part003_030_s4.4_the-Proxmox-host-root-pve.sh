pct exec 109 -- bash -c '
runuser -u postgres -- psql -X -d postgres -c "
SELECT pg_reload_conf();
"

echo
echo "===== POSTGRESQL SERVICE STATUS ====="
systemctl is-active postgresql
'
