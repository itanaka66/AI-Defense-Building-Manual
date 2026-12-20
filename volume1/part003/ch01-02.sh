# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 1: Preparing the Target Database
# Section: 1.2 Checking the Contents of security_workbench
# Run on: the Proxmox host (root@pve)
# Script 2 of chapter 1 in this part

pct exec 109 -- bash -c '
runuser -u postgres -- psql -X -d security_workbench -P pager=off -c "
SELECT
    schemaname AS schema,
    tablename AS table,
    tableowner AS owner
FROM pg_tables
WHERE schemaname NOT IN (
    '\''pg_catalog'\'',
    '\''information_schema'\''
)
ORDER BY schemaname, tablename;
"
'
