# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 29 — Chapter 3: Confirming in PostgreSQL
# Run on: postgresql
# Script 4 of chapter 3 in this part

psql -d security_workbench -X -P pager=off -c "
SELECT
    COUNT(*) AS ingested_last_5m,
    MAX(ingested_at) AS latest_ingested_at
FROM incident.alert_events
WHERE ingested_at >= NOW() - INTERVAL '5 minutes';
"
