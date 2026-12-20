# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 5: Restoring to LXC 110 and Testing
# Section: 5.5 Reading the Data
# Run on: pve
# Script 9 of chapter 5 in this part

pct exec 110 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT datname, pg_size_pretty(pg_database_size(datname)) AS size
FROM pg_database
WHERE datallowconn
ORDER BY datname;
"

pct exec 110 -- runuser -u postgres -- psql -X -d security_workbench -c "
SELECT
  COUNT(*) AS total_records,
  COUNT(DISTINCT event_id) AS unique_event_ids,
  MIN(event_timestamp) AS oldest_event,
  MAX(event_timestamp) AS newest_event
FROM incident.alert_events;
"
