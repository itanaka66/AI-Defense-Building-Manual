# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 4: Size and Connections
# Section: 4.1 Table Size and VACUUM
# Run on: postgresql
# Script 1 of chapter 4 in this part

sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    schemaname,
    relname AS table_name,
    pg_size_pretty(pg_relation_size(relid)) AS table_size,
    pg_size_pretty(pg_indexes_size(relid)) AS indexes_size,
    pg_size_pretty(pg_total_relation_size(relid)) AS total_size,
    n_live_tup AS estimated_live_rows,
    n_dead_tup AS estimated_dead_rows,
    last_vacuum,
    last_autovacuum,
    last_analyze,
    last_autoanalyze
FROM pg_stat_user_tables
WHERE schemaname = 'incident'
  AND relname = 'alert_events';
"
