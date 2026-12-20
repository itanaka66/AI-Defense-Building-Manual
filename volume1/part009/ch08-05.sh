# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 8: Measuring the Ingestion Delay Again
# Section: 8.2 Connecting as dbadmin
# Run on: LXC 109 postgresql (root)
# Script 5 of chapter 8 in this part

psql -X -h 127.0.0.1 -U dbadmin -d security_workbench -W -c "
SELECT
    current_user,
    current_database(),
    current_timestamp;
"
