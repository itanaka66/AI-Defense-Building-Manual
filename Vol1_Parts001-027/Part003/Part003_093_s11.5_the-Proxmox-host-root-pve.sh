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
