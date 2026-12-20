# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 12: Automatic Start and Auditing the Collected Data
# Section: 12.2 Auditing Collection Counts and Gaps
# Run on: the Proxmox host (root@pve)
# Script 6 of chapter 12 in this part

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
