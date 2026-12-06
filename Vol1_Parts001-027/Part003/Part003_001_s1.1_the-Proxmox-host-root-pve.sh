pct exec 109 -- bash -c '
echo "===== POSTGRESQL DATABASE INVENTORY ====="

runuser -u postgres -- psql -X -P pager=off -c "
SELECT
    datname AS database,
    pg_catalog.pg_get_userbyid(datdba) AS owner,
    pg_size_pretty(pg_database_size(datname)) AS size,
    datallowconn AS allow_connections
FROM pg_database
WHERE datistemplate = false
ORDER BY datname;
"

echo
echo "===== POSTGRESQL VERSION ====="
runuser -u postgres -- psql -X -Atc "SELECT version();"
'
