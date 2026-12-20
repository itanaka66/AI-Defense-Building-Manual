# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 1: Preparing the Target Database
# Section: 1.3 Creating the Dedicated Schema
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 1 in this part

pct exec 109 -- bash -c '
set -e

runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 \
  -d security_workbench \
  -c "CREATE SCHEMA incident AUTHORIZATION postgres;"

echo
echo "===== VERIFY INCIDENT SCHEMA ====="

runuser -u postgres -- psql -X -d security_workbench -c "
SELECT
    schema_name,
    schema_owner
FROM information_schema.schemata
WHERE schema_name = '\''incident'\'';
"
'
