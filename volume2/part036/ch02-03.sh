# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 2: The Table and Permissions
# Section: 2.2 Permissions of the Collector's Role
# Run on: postgresql
# Script 3 of chapter 2 in this part

sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    rolname,
    rolsuper AS is_superuser,
    rolinherit AS inherits_roles,
    rolcreaterole AS can_create_roles,
    rolcreatedb AS can_create_databases,
    rolcanlogin AS can_login,
    rolreplication AS can_replicate,
    rolbypassrls AS bypasses_row_security
FROM pg_roles
WHERE rolname = 'wazuh_collector';
"
