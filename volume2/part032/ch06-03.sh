# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 32 — Chapter 6: Checks After the Recovery
# Section: 6.2 The Normal Collector
# Run on: postgresql
# Script 3 of chapter 6 in this part

sudo -u postgres psql -d security_workbench -c "
SELECT
    COUNT(*) AS records_last_30_minutes,
    COUNT(DISTINCT event_id) AS unique_event_ids,
    MAX(ingested_at) AS latest_ingested_at,
    MAX(event_timestamp) AS latest_event_timestamp
FROM incident.alert_events
WHERE ingested_at >= NOW() - INTERVAL '30 minutes';
"
