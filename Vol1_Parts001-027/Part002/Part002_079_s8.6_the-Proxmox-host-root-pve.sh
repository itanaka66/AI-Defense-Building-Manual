pct exec 109 -- bash -c '
CONF=/etc/postgresql/17/main/postgresql.conf
AUTO=/var/lib/postgresql/17/main/postgresql.auto.conf

echo "===== MAIN CONFIG ====="
grep -nEi "^[[:space:]]*(include|include_dir|include_if_exists|log_connections|log_disconnections)" "$CONF" || true

echo
echo "===== AUTO CONFIG ====="
if [ -f "$AUTO" ]; then
    grep -nEi "^[[:space:]]*(log_connections|log_disconnections)" "$AUTO" || true
else
    echo "postgresql.auto.conf not found"
fi

echo
echo "===== CONFIG DIRECTORY ====="
ls -la /etc/postgresql/17/main/conf.d 2>/dev/null || true
'
