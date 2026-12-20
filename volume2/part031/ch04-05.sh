# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 4: Recording the State Before the Switch
# Section: 4.3 Service and Storage Status
# Run on: postgresql
# Script 5 of chapter 4 in this part

psql -d security_workbench -c "SELECT COUNT(*) AS events_last_15m, COUNT(DISTINCT event_id) AS distinct_event_ids, MAX(ingested_at) AS latest_ingested_at FROM incident.alert_events WHERE ingested_at >= NOW() - INTERVAL '15 minutes';"
