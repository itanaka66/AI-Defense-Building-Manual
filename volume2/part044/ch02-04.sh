# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 44 — Chapter 2: Starting and Checking CTID 310
# Section: 2.4 Owners, Extensions, Indexes and Logs
# Run on: pve
# Script 4 of chapter 2 in this part

echo "===== DATABASE OWNERS ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT datname, pg_get_userbyid(datdba) AS owner
FROM pg_database
WHERE datistemplate = false
ORDER BY datname;
"

echo
echo "===== POSTGRESQL ROLES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT rolname, rolsuper, rolcreaterole, rolcreatedb, rolcanlogin
FROM pg_roles
WHERE rolname !~ '^pg_'
ORDER BY rolname;
"

echo
echo "===== INSTALLED EXTENSIONS BY DATABASE ====="
pct exec 310 -- bash -c '
for db in $(runuser -u postgres -- psql -X -At -d postgres -c "SELECT datname FROM pg_database WHERE datistemplate = false AND datallowconn = true ORDER BY datname"); do
    echo "--- DATABASE: $db ---"
    runuser -u postgres -- psql -X -d "$db" -c "
    SELECT extname, extversion
    FROM pg_extension
    ORDER BY extname;
    "
done
'

echo
echo "===== INVALID INDEX CHECK ====="
pct exec 310 -- bash -c '
for db in $(runuser -u postgres -- psql -X -At -d postgres -c "SELECT datname FROM pg_database WHERE datistemplate = false AND datallowconn = true ORDER BY datname"); do
    echo "--- DATABASE: $db ---"
    runuser -u postgres -- psql -X -d "$db" -c "
    SELECT n.nspname AS schema_name, c.relname AS index_name,
           i.indisvalid, i.indisready
    FROM pg_index i
    JOIN pg_class c ON c.oid = i.indexrelid
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE NOT i.indisvalid OR NOT i.indisready;
    "
done
'

echo
echo "===== POSTGRESQL STARTUP LOG ====="
pct exec 310 -- bash -c \
'tail -n 100 /var/log/postgresql/postgresql-17-main.log'
