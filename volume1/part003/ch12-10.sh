# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 12: Automatic Start and Auditing the Collected Data
# Section: 12.4 Reconciling Counts with the Wazuh Side
# Run on: the Proxmox host (root@pve)
# Script 10 of chapter 12 in this part

pct exec 109 -- runuser -u postgres -- \
  psql -X -d security_workbench -c "
SELECT
    agent_id,
    agent_name,
    COUNT(*) AS db_events,
    MIN(event_timestamp) AS first_event,
    MAX(event_timestamp) AS latest_event,
    MAX(ingested_at) AS latest_ingested_at
FROM incident.alert_events
GROUP BY agent_id, agent_name
ORDER BY agent_id;
"
