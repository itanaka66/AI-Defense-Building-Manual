# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 11: Checking Operation with Real Alerts
# Section: 11.5 Checking the DB Insert
# Run on: the Proxmox host (root@pve)
# Script 9 of chapter 11 in this part

pct exec 109 -- runuser -u postgres -- \
  psql -X -d security_workbench -c "
SELECT
    event_id,
    event_timestamp,
    rule_id,
    rule_level,
    rule_description,
    agent_id,
    agent_name,
    manager_name,
    rule_groups,
    srcip
FROM incident.alert_events
WHERE event_id = '1795000021.2810167';
"
