# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 30 — Chapter 3: Applying the Fix
# Section: 3.3 Checking the Connection
# Run on: postgresql
# Script 12 of chapter 3 in this part

psql -d security_workbench -c "SELECT COUNT(*) AS recent_events, COUNT(DISTINCT event_id) AS distinct_events, MAX(ingested_at) AS latest_ingested_at FROM incident.alert_events WHERE ingested_at >= TIMESTAMPTZ '2026-11-21 11:09:11+00';"
