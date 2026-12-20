# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 2: Checking Ingestion After Deployment
# Section: 2.1 The DB Baseline
# Run on: LXC 109 postgresql (root)
# Script 1 of chapter 2 in this part

sudo -u postgres psql -X -d security_workbench -c "
SELECT
    COUNT(*) AS total_events,
    MAX(ingested_at) AS latest_ingested_at,
    MAX(event_timestamp) AS latest_event_timestamp
FROM incident.alert_events;
"
