# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 10: Redeploying and Checking Operation
# Section: 10.4 Reconciling Counts Between Wazuh and PostgreSQL
# Run on: LXC 109 postgresql (root)
# Script 7 of chapter 10 in this part

sudo -u postgres psql -X -d security_workbench -c "
SELECT
    COUNT(*) AS total_events,
    MAX(event_timestamp) AS latest_event_timestamp,
    MAX(ingested_at) AS latest_ingested_at,
    COUNT(*) FILTER (
        WHERE ingested_at >= NOW() - INTERVAL '15 minutes'
    ) AS ingested_last_15m
FROM incident.alert_events;
"
