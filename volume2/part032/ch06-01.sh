# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 32 — Chapter 6: Checks After the Recovery
# Section: 6.1 Counts in PostgreSQL
# Run on: postgresql
# Script 1 of chapter 6 in this part

sudo -u postgres psql -d security_workbench -c "
SELECT
    (event_timestamp AT TIME ZONE 'UTC')::date AS event_date,
    COUNT(*) AS total_records,
    COUNT(DISTINCT event_id) AS unique_event_ids,
    COUNT(*) - COUNT(DISTINCT event_id) AS duplicate_ids,
    MIN(event_timestamp AT TIME ZONE 'UTC') AS first_event_utc,
    MAX(event_timestamp AT TIME ZONE 'UTC') AS last_event_utc
FROM incident.alert_events
WHERE event_timestamp >= TIMESTAMPTZ '2026-11-17 00:00:00+00'
  AND event_timestamp <  TIMESTAMPTZ '2026-11-19 00:00:00+00'
GROUP BY (event_timestamp AT TIME ZONE 'UTC')::date
ORDER BY event_date;
"
