# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 7: The PostgreSQL Logical Backup Script
# Section: 7.1 Destination and Tools
# Run on: pve
# Script 2 of chapter 7 in this part

echo "===== LXC 109 STATUS ====="
pct status 109

echo
echo "===== POSTGRESQL VERSION AND TIMEZONE ====="
pct exec 109 -- bash -lc '
  pg_dump --version
  pg_dumpall --version
  date "+%Y-%m-%d %H:%M:%S %Z %z"
  timedatectl show -p Timezone 2>/dev/null
'

echo
echo "===== DATABASE LIST ====="
pct exec 109 -- runuser -u postgres -- psql -X -At -d postgres -c "
SELECT datname
FROM pg_database
WHERE datallowconn
  AND NOT datistemplate
ORDER BY datname;
"

echo
echo "===== POSTGRESQL BACKUP TOOL AVAILABILITY ====="
pct exec 109 -- bash -lc '
  command -v pg_dump
  command -v pg_dumpall
  command -v psql
  command -v runuser
'
