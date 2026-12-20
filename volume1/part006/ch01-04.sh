# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 1: Guaranteeing No Duplicates
# Section: 1.3 Privileges of the Collector's Role
# Run on: LXC 109 postgresql (root)
# Script 4 of chapter 1 in this part

sudo -u postgres psql -X -d security_workbench -c "
SELECT
    rolname,
    rolsuper,
    rolcreatedb,
    rolcreaterole
FROM pg_roles
WHERE rolname = 'wazuh_collector';
"
