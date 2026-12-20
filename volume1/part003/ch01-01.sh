# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 1: Preparing the Target Database
# Section: 1.1 Checking the Existing Databases
# Run on: the Proxmox host (root@pve)
# Script 1 of chapter 1 in this part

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
