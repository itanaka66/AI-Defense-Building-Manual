-- AI Autonomous Cyber Defense System Build Manual
-- Volume 2, Part 32 — Chapter 3: Looking for Events That Were Not Saved
-- Section: 3.2 Daily Counts in PostgreSQL
-- Run on: postgresql
-- Script 3 of chapter 3 in this part

SELECT
    (event_timestamp AT TIME ZONE 'UTC')::date AS utc_date,
    COUNT(*) AS db_events,
    COUNT(DISTINCT event_id) AS distinct_event_ids,
    MIN(event_timestamp) AS first_event,
    MAX(event_timestamp) AS last_event
FROM incident.alert_events
WHERE event_timestamp >= TIMESTAMPTZ '2026-11-17 00:00:00+00'
  AND event_timestamp <  TIMESTAMPTZ '2026-11-23 00:00:00+00'
GROUP BY 1
ORDER BY 1;
