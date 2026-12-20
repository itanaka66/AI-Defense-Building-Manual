# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 5: WAL and Checkpoints
# Section: 5.3 Checkpoint History
# Run on: postgresql
# Script 3 of chapter 5 in this part

sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'pg_catalog'
  AND table_name = 'pg_stat_checkpointer'
ORDER BY ordinal_position;
"
