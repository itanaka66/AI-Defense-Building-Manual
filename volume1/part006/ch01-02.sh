# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 1: Guaranteeing No Duplicates
# Section: 1.2 Constraints on the DB Side
# Run on: LXC 109 postgresql (root)
# Script 2 of chapter 1 in this part

sudo -u postgres psql -X -d security_workbench -c "
SELECT
    c.conname AS constraint_name,
    c.contype AS constraint_type,
    pg_get_constraintdef(c.oid) AS definition
FROM pg_constraint c
WHERE c.conrelid = 'incident.alert_events'::regclass

UNION ALL

SELECT
    i.indexname,
    'INDEX',
    i.indexdef
FROM pg_indexes i
WHERE i.schemaname = 'incident'
  AND i.tablename = 'alert_events'
ORDER BY 1;
"
