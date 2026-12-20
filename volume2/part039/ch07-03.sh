# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 7: The PostgreSQL Logical Backup Script
# Section: 7.1 Destination and Tools
# Run on: pve
# Script 3 of chapter 7 in this part

echo "===== DATABASE SIZES ====="
pct exec 109 -- runuser -u postgres -- psql -X -P pager=off -d postgres -c "
SELECT
  datname AS database,
  pg_size_pretty(pg_database_size(datname)) AS size
FROM pg_database
WHERE datallowconn
  AND NOT datistemplate
ORDER BY pg_database_size(datname) DESC;
"

echo
echo "===== INSTALLED EXTENSIONS ====="
pct exec 109 -- bash -lc '
for db in $(runuser -u postgres -- psql -X -At -d postgres -c "
  SELECT datname
  FROM pg_database
  WHERE datallowconn AND NOT datistemplate
  ORDER BY datname
"); do
  echo "--- $db ---"
  runuser -u postgres -- psql -X -At -d "$db" -c "
    SELECT extname || E'\'' '\''
           || extversion
    FROM pg_extension
    ORDER BY extname;
  "
done
'

echo
echo "===== PGVECTOR PACKAGE ====="
pct exec 109 -- dpkg-query -W -f='${Package} ${Version}\n' postgresql-17-pgvector
