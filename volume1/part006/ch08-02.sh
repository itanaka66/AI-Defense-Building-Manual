# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 8: Auditing Ingestion After the Restart
# Section: 8.2 Continued Ingestion
# Run on: LXC 109 postgresql (root)
# Script 2 of chapter 8 in this part

sudo -u postgres psql -X -d security_workbench -c "
SELECT
    COUNT(*) AS total_events,
    COUNT(*) FILTER (
        WHERE ingested_at >= NOW() - INTERVAL '1 hour'
    ) AS ingested_last_1h,
    COUNT(*) FILTER (
        WHERE ingested_at >= NOW() - INTERVAL '24 hours'
    ) AS ingested_last_24h,
    MAX(event_timestamp) AS latest_event_timestamp,
    MAX(ingested_at) AS latest_ingested_at,
    NOW() AS database_time
FROM incident.alert_events;
"
