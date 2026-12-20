# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 4: The PostgreSQL Backup Method
# Section: 4.2 Roles, Tablespaces and Extensions
# Run on: pve
# Script 2 of chapter 4 in this part

echo "===== BACKUP TOOL VERSIONS ====="
pct exec 109 -- pg_dump --version
pct exec 109 -- pg_dumpall --version

echo
echo "===== POSTGRESQL ROLES (NO PASSWORD DATA) ====="
pct exec 109 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c "
SELECT rolname, rolsuper, rolcreatedb, rolcreaterole, rolreplication, rolcanlogin
FROM pg_roles
ORDER BY rolname;
"

echo
echo "===== TABLESPACES ====="
pct exec 109 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c "
SELECT spcname, pg_tablespace_location(oid) AS location
FROM pg_tablespace
ORDER BY spcname;
"

echo
echo "===== INSTALLED EXTENSIONS PER DATABASE ====="
pct exec 109 -- bash -lc '
runuser -u postgres -- psql -X -d postgres -Atc "
SELECT datname
FROM pg_database
WHERE datallowconn = true AND NOT datistemplate
ORDER BY datname;
" | while IFS= read -r db; do
  echo "--- DATABASE: $db ---"
  runuser -u postgres -- psql -X -d "$db" -Atc "
  SELECT extname || '\'' | version='\'' || extversion
  FROM pg_extension
  ORDER BY extname;
  "
done
'
