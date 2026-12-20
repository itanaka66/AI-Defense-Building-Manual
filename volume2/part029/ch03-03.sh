# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 29 — Chapter 3: Confirming in PostgreSQL
# Run on: postgresql
# Script 3 of chapter 3 in this part

psql -d security_workbench -X -P pager=off -c "
SELECT
    COUNT(*) AS ingested_after_restart,
    COUNT(DISTINCT event_id) AS unique_event_ids,
    MIN(ingested_at) AS first_ingested_at,
    MAX(ingested_at) AS latest_ingested_at
FROM incident.alert_events
WHERE ingested_at >= TIMESTAMPTZ '2026-11-21 10:45:16+00';
"
