# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 41 — Chapter 5: Checking the Restored PostgreSQL
# Section: 5.3 Databases and Extensions
# Run on: pve
# Script 3 of chapter 5 in this part

echo "===== POSTGRESQL VERSION ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -Atqc \
  "SELECT version();"

echo
echo "===== DATABASE INVENTORY ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c \
  "SELECT datname, pg_size_pretty(pg_database_size(datname)) AS size
   FROM pg_database
   WHERE datallowconn AND NOT datistemplate
   ORDER BY datname;"

echo
echo "===== CONNECTIVITY TEST FOR ALL DATABASES ====="
pct exec 310 -- bash -lc '
while IFS= read -r db; do
  [ -n "$db" ] || continue
  printf "%-24s " "$db"
  runuser -u postgres -- psql -X -d "$db" -Atqc \
    "SELECT current_database() || E'\'' : CONNECTED'\'';" 2>&1
done < <(
  runuser -u postgres -- psql -X -d postgres -Atqc \
    "SELECT datname FROM pg_database WHERE datallowconn AND NOT datistemplate ORDER BY datname"
)
'

echo
echo "===== INSTALLED EXTENSIONS BY DATABASE ====="
pct exec 310 -- bash -lc '
while IFS= read -r db; do
  [ -n "$db" ] || continue
  echo "--- $db ---"
  runuser -u postgres -- psql -X -d "$db" -P pager=off -c \
    "SELECT extname, extversion FROM pg_extension ORDER BY extname;"
done < <(
  runuser -u postgres -- psql -X -d postgres -Atqc \
    "SELECT datname FROM pg_database WHERE datallowconn AND NOT datistemplate ORDER BY datname"
)
'
