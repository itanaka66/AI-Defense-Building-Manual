-- AI Autonomous Cyber Defense System Build Manual
-- Volume 2, Part 32 — Chapter 3: Looking for Events That Were Not Saved
-- Section: 3.2 Daily Counts in PostgreSQL
-- Run on: postgresql
-- Script 4 of chapter 3 in this part

SELECT
    COUNT(*) AS db_events_before_1100_utc,
    MIN(event_timestamp) AS first_event,
    MAX(event_timestamp) AS last_event,
    MIN(ingested_at) AS first_ingested_at,
    MAX(ingested_at) AS last_ingested_at
FROM incident.alert_events
WHERE event_timestamp >= TIMESTAMPTZ '2026-11-18 00:00:00+00'
  AND event_timestamp <  TIMESTAMPTZ '2026-11-18 11:00:00+00';
