# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 10: Redeploying and Checking Operation
# Section: 10.4 Reconciling Counts Between Wazuh and PostgreSQL
# Run on: LXC 109 postgresql (root)
# Script 11 of chapter 10 in this part

sudo -u postgres psql -X -d security_workbench -c "
SELECT
    COUNT(*) AS total_events,
    COUNT(*) FILTER (
        WHERE event_timestamp >= TIMESTAMPTZ '2026-11-18 11:00:59+00'
    ) AS events_in_comparison_period,
    MAX(event_timestamp) AS latest_event_timestamp,
    MAX(ingested_at) AS latest_ingested_at,
    COUNT(*) FILTER (
        WHERE ingested_at >= NOW() - INTERVAL '5 minutes'
    ) AS ingested_last_5m
FROM incident.alert_events;
"
