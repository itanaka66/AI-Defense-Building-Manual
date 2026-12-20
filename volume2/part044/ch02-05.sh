# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 44 — Chapter 2: Starting and Checking CTID 310
# Section: 2.4 Owners, Extensions, Indexes and Logs
# Run on: pve
# Script 5 of chapter 2 in this part

echo "===== POSTGRESQL ROLES (CORRECTED) ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT rolname, rolsuper, rolcreaterole, rolcreatedb, rolcanlogin
FROM pg_roles
WHERE left(rolname, 3) <> 'pg_'
ORDER BY rolname;
"

echo
echo "===== PG_AMCHECK AVAILABILITY ====="
pct exec 310 -- bash -c '
if command -v pg_amcheck >/dev/null 2>&1; then
    command -v pg_amcheck
    pg_amcheck --version
else
    echo "pg_amcheck: NOT INSTALLED"
fi
'

echo
echo "===== POSTGRESQL ERROR LOG SUMMARY ====="
pct exec 310 -- bash -c "
grep -Ei 'FATAL|PANIC|ERROR|corrupt|invalid page|checksum' \
  /var/log/postgresql/postgresql-17-main.log | tail -n 80
"

echo
echo "===== CT310 ROOT FILESYSTEM USAGE ====="
pct exec 310 -- df -h /
