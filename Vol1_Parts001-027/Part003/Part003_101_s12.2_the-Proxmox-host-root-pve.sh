pct exec 109 -- runuser -u postgres -- \
  psql -X -d security_workbench -c "
SELECT
    decoder_name,
    COUNT(*) AS total,
    COUNT(*) FILTER (
        WHERE cardinality(rule_groups) = 0
    ) AS empty_rule_groups,
    COUNT(*) FILTER (
        WHERE jsonb_typeof(mitre) = 'object'
          AND mitre <> '{}'::jsonb
    ) AS has_mitre,
    COUNT(*) FILTER (
        WHERE srcip IS NOT NULL
    ) AS has_srcip,
    COUNT(*) FILTER (
        WHERE srcport IS NOT NULL
    ) AS has_srcport
FROM incident.alert_events
GROUP BY decoder_name
ORDER BY total DESC;
"
