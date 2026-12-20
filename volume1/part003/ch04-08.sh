# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 4: A Dedicated Access Rule and Enabling Login
# Section: 4.5 Enabling Login
# Run on: the Proxmox host (root@pve)
# Script 8 of chapter 4 in this part

pct exec 109 -- bash -c '
set -e

runuser -u postgres -- psql -X -d security_workbench -c "
ALTER ROLE wazuh_collector LOGIN;
"

echo
echo "===== ROLE SECURITY CHECK ====="

runuser -u postgres -- psql -X -d security_workbench -P pager=off -c "
SELECT
    rolname,
    rolcanlogin,
    rolsuper,
    rolcreatedb,
    rolcreaterole,
    rolreplication,
    rolbypassrls
FROM pg_roles
WHERE rolname = '\''wazuh_collector'\'';
"
'
