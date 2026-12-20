# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 1: Preparing the Target Database
# Section: 1.4 Creating the Collector Role
# Run on: the Proxmox host (root@pve)
# Script 7 of chapter 1 in this part

pct exec 109 -- bash -c '
set -e

runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 \
  -d security_workbench \
  -c "CREATE ROLE wazuh_collector
      NOLOGIN
      NOSUPERUSER
      NOCREATEDB
      NOCREATEROLE
      NOREPLICATION
      NOBYPASSRLS
      NOINHERIT;"

echo
echo "===== VERIFY COLLECTOR ROLE ====="

runuser -u postgres -- psql -X -P pager=off -c "
SELECT
    rolname,
    rolsuper,
    rolcreatedb,
    rolcreaterole,
    rolreplication,
    rolbypassrls,
    rolinherit,
    rolcanlogin
FROM pg_roles
WHERE rolname = '\''wazuh_collector'\'';
"
'
