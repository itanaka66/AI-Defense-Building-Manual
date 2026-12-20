# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 4: The PostgreSQL Backup Method
# Section: 4.1 PostgreSQL's State
# Run on: pve
# Script 1 of chapter 4 in this part

echo "===== POSTGRESQL SERVICE STATUS ====="
pct exec 109 -- pg_isready

echo
echo "===== POSTGRESQL VERSION AND DATABASE SIZES ====="
pct exec 109 -- runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 -At -F '|' -c "
SELECT version();
SELECT datname, pg_size_pretty(pg_database_size(datname))
FROM pg_database
WHERE datallowconn
ORDER BY pg_database_size(datname) DESC;
"

echo
echo "===== POSTGRESQL WAL CONFIGURATION ====="
pct exec 109 -- runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 -At -F '|' -c "
SHOW archive_mode;
SHOW wal_level;
SHOW max_wal_size;
SHOW data_directory;
"

echo
echo "===== POSTGRESQL WAL DIRECTORY SIZE ====="
pct exec 109 -- runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 -At -c "
SELECT pg_size_pretty(COALESCE(SUM(size), 0))
FROM pg_ls_waldir();
"
