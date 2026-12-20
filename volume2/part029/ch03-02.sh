# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 29 — Chapter 3: Confirming in PostgreSQL
# Run on: postgresql
# Script 2 of chapter 3 in this part

psql -d security_workbench -X -P pager=off -c "
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'incident'
  AND table_name = 'alert_events'
ORDER BY ordinal_position;
"
