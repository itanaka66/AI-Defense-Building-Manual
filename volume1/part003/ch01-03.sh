# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 1: Preparing the Target Database
# Section: 1.2 Checking the Contents of security_workbench
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 1 in this part

pct exec 109 -- bash -c '
runuser -u postgres -- psql -X -d security_workbench -P pager=off -c "
SELECT schema_name, schema_owner
FROM information_schema.schemata
WHERE schema_name NOT IN (
    '\''pg_catalog'\'',
    '\''information_schema'\''
)
ORDER BY schema_name;
"

echo "===== ROLES ====="

runuser -u postgres -- psql -X -d security_workbench -P pager=off -c "
SELECT rolname, rolsuper, rolcreatedb, rolcreaterole, rolcanlogin
FROM pg_roles
WHERE rolname IN (
    '\''security_workbench'\'',
    '\''postgres'\''
)
ORDER BY rolname;
"
'
