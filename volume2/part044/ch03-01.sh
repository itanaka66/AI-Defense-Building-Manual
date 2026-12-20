# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 44 — Chapter 3: Comparing with Production
# Section: 3.1 Database Names and Sizes
# Run on: pve
# Script 1 of chapter 3 in this part

echo "===== CT109 PRODUCTION STATUS ====="
pct status 109

echo
echo "===== CT310 RESTORE TEST STATUS ====="
pct status 310

echo
echo "===== DATABASE INVENTORY COMPARISON ====="
for CT in 109 310; do
    echo
    echo "===== CT${CT} ====="
    pct exec "$CT" -- runuser -u postgres -- psql -X -d postgres -P pager=off -c "
    SELECT
        d.datname AS database_name,
        pg_database_size(d.datname) AS size_bytes,
        pg_size_pretty(pg_database_size(d.datname)) AS size,
        (
            SELECT count(*)
            FROM information_schema.tables t
            WHERE t.table_schema NOT IN ('pg_catalog', 'information_schema')
              AND t.table_type = 'BASE TABLE'
              AND t.table_catalog = d.datname
        ) AS base_tables
    FROM pg_database d
    WHERE d.datistemplate = false
    ORDER BY d.datname;
    "
done

echo
echo "===== RESTORE TEST CONTAINER CONFIGURATION ====="
pct config 310 | grep -E '^(hostname|onboot|net[0-9]+|rootfs|unprivileged):'
