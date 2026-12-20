# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 2: Reconciling Wazuh and the DB Event by Event
# Section: 2.4 Fixing the Range to Reconcile
# Run on: LXC 109 postgresql (root)
# Script 7 of chapter 2 in this part

sudo -u postgres psql -X -P pager=off -d security_workbench -c "
SELECT
    COUNT(*) AS db_rows,
    COUNT(DISTINCT event_id) AS unique_event_ids,
    MIN(event_timestamp) AS earliest_event,
    MAX(event_timestamp) AS latest_event,
    MIN(ingested_at) AS first_ingested,
    MAX(ingested_at) AS last_ingested
FROM incident.alert_events
WHERE event_timestamp >= TIMESTAMPTZ '2026-11-18 15:15:10.963+00'
  AND event_timestamp <= TIMESTAMPTZ '2026-11-18 20:31:14.188+00';
"
