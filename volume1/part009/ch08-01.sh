# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 8: Measuring the Ingestion Delay Again
# Section: 8.1 Preparing a Role for Aggregation
# Run on: LXC 109 postgresql (root)
# Script 1 of chapter 8 in this part

echo "=== DBADMIN ROLE STATUS ==="
sudo -u postgres psql -X -d security_workbench -c "
SELECT
    rolname,
    rolsuper,
    rolcreatedb,
    rolcreaterole,
    rolcanlogin
FROM pg_roles
WHERE rolname = 'dbadmin';
"
