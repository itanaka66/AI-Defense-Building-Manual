# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 44 — Chapter 2: Starting and Checking CTID 310
# Section: 2.3 List of Databases
# Run on: pve
# Script 3 of chapter 2 in this part

echo "===== POSTGRESQL VERSION ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "SELECT version();"

echo
echo "===== DATABASE INVENTORY ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT
    datname AS database_name,
    pg_size_pretty(pg_database_size(datname)) AS database_size,
    datallowconn AS connections_allowed
FROM pg_database
WHERE datistemplate = false
ORDER BY datname;
"

echo
echo "===== USER TABLE COUNTS BY DATABASE ====="
pct exec 310 -- bash -c '
for db in $(runuser -u postgres -- psql -X -At -d postgres -c "SELECT datname FROM pg_database WHERE datistemplate = false AND datallowconn = true ORDER BY datname"); do
    echo "--- DATABASE: $db ---"
    runuser -u postgres -- psql -X -d "$db" -c "
    SELECT
        count(*) FILTER (WHERE table_type = '\''BASE TABLE'\'') AS base_tables,
        count(*) FILTER (WHERE table_type = '\''VIEW'\'') AS views
    FROM information_schema.tables
    WHERE table_schema NOT IN ('\''pg_catalog'\'', '\''information_schema'\'');
    "
done
'

echo
echo "===== DATABASE RECOVERY STATUS ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT
    pg_is_in_recovery() AS in_recovery,
    current_setting('data_directory') AS data_directory,
    current_setting('server_version') AS server_version;
"
