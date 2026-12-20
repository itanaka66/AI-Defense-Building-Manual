# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 11: Activating the Fixes (Restart)
# Section: 11.4 Ingestion and Keeping Up with the Read Position
# Run on: LXC 109 postgresql (root)
# Script 5 of chapter 11 in this part

sudo -u postgres psql -d security_workbench -c "
SELECT
    COUNT(*) AS total_events,
    MAX(ingested_at) AS latest_ingested_at
FROM incident.alert_events;
"
