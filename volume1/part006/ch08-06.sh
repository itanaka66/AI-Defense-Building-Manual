# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 8: Auditing Ingestion After the Restart
# Section: 8.5 Keeping Up with Reading and the Count After the Restart
# Run on: LXC 109 postgresql (root)
# Script 6 of chapter 8 in this part

sudo -u postgres psql -X -d security_workbench -c "
SELECT
    COUNT(*) AS inserted_after_restart,
    COUNT(DISTINCT event_id) AS unique_events,
    COUNT(*) - COUNT(DISTINCT event_id) AS duplicate_excess,
    MIN(ingested_at) AS first_ingested,
    MAX(ingested_at) AS latest_ingested
FROM incident.alert_events
WHERE ingested_at >= TIMESTAMPTZ '2026-11-18 20:54:31+00';
"
