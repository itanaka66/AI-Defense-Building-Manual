# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 4: Size and Connections
# Section: 4.3 Database Size
# Run on: postgresql
# Script 3 of chapter 4 in this part

sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    datname AS database_name,
    pg_size_pretty(pg_database_size(datname)) AS database_size,
    pg_database_size(datname) AS database_size_bytes
FROM pg_database
WHERE datname = 'security_workbench';
"
