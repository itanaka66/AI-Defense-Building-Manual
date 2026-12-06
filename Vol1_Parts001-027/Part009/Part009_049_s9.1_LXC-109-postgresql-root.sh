psql -X -P pager=off -h 127.0.0.1 -U dbadmin \
  -d security_workbench -W -c "
SELECT
    rule_id,
    rule_level,
    rule_description,
    rule_groups,
    agent_name,
    COUNT(*) AS event_count,
    MIN(event_timestamp) AS first_event,
    MAX(event_timestamp) AS last_event
FROM incident.alert_events
WHERE event_timestamp >= NOW() - INTERVAL '24 hours'
  AND rule_id IN (
      40704, 100103, 510, 2904, 23502,
      2902, 87203, 2901, 5501, 5502,
      5138, 550, 5407, 19011, 5901,
      5902, 100102
  )
GROUP BY
    rule_id,
    rule_level,
    rule_description,
    rule_groups,
    agent_name
ORDER BY event_count DESC
LIMIT 30;
"
