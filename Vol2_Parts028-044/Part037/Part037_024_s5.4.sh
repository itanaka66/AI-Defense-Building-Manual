echo "===== POSTGRESQL SERVICE STATUS ====="
pct exec 110 -- systemctl is-active postgresql@17-main

echo "===== POSTGRESQL CLUSTER STATUS ====="
pct exec 110 -- pg_lsclusters

echo "===== POSTGRESQL PROCESS ====="
pct exec 110 -- pgrep -a postgres
