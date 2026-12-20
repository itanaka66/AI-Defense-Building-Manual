# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 4: Size and Connections
# Section: 4.2 Connection Count
# Run on: postgresql
# Script 2 of chapter 4 in this part

sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    current_setting('max_connections') AS max_connections,
    COUNT(*) AS total_connections,
    COUNT(*) FILTER (WHERE state = 'active') AS active_connections,
    COUNT(*) FILTER (WHERE state = 'idle') AS idle_connections,
    COUNT(*) FILTER (WHERE state = 'idle in transaction') AS idle_in_transaction,
    COUNT(*) FILTER (WHERE usename = 'wazuh_collector') AS collector_connections
FROM pg_stat_activity;
"
