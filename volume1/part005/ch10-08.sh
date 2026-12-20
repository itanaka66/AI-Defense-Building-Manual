# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 10: Redeploying and Checking Operation
# Section: 10.4 Reconciling Counts Between Wazuh and PostgreSQL
# Run on: LXC 109 postgresql (root)
# Script 8 of chapter 10 in this part

sudo -u postgres psql -X -d security_workbench -c "
SELECT
    COUNT(*) AS total_events,
    MIN(event_timestamp) AS earliest_event,
    MAX(event_timestamp) AS latest_event,
    MIN(ingested_at) AS earliest_ingested,
    MAX(ingested_at) AS latest_ingested
FROM incident.alert_events;
"
