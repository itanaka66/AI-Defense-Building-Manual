# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 2: Reconciling Wazuh and the DB Event by Event
# Section: 2.3 Checking That the Latest Alerts Are Ingested
# Run on: LXC 109 postgresql (root)
# Script 5 of chapter 2 in this part

sudo -u postgres psql -X -P pager=off -d security_workbench -c "
SELECT
    event_id,
    event_timestamp,
    ingested_at,
    rule_id,
    agent_id
FROM incident.alert_events
WHERE event_id IN (
    '1795033806.3121490',
    '1795033806.3122882',
    '1795033806.3123268'
)
ORDER BY event_timestamp, event_id;
"
