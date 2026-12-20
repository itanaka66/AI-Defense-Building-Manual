# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 3: Testing Duplicate Handling on the Real DB
# Section: 3.3 Confirming That No Test Data Remains
# Run on: LXC 109 postgresql (root)
# Script 2 of chapter 3 in this part

sudo -u postgres psql -X -d security_workbench -c "
SELECT
    COUNT(*) AS total_events,
    COUNT(*) FILTER (
        WHERE event_id LIKE 'step33020e-%'
    ) AS remaining_test_events,
    MAX(ingested_at) AS latest_ingested_at
FROM incident.alert_events;
"
