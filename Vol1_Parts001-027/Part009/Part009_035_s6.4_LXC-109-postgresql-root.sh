runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
"SELECT
    COUNT(*) AS events,
    ROUND(AVG(EXTRACT(EPOCH FROM (ingested_at - event_timestamp)))::numeric, 2) AS avg_delay_seconds,
    ROUND(
        percentile_cont(0.50) WITHIN GROUP (
            ORDER BY EXTRACT(EPOCH FROM (ingested_at - event_timestamp))
        )::numeric, 2
    ) AS p50_delay_seconds,
    ROUND(
        percentile_cont(0.95) WITHIN GROUP (
            ORDER BY EXTRACT(EPOCH FROM (ingested_at - event_timestamp))
        )::numeric, 2
    ) AS p95_delay_seconds,
    ROUND(MAX(EXTRACT(EPOCH FROM (ingested_at - event_timestamp)))::numeric, 2) AS max_delay_seconds
 FROM incident.alert_events
 WHERE ingested_at > now() - interval '1 hour'
   AND ingested_at - event_timestamp BETWEEN interval '0 seconds' AND interval '10 minutes'
   AND NOT (
       event_timestamp >= timestamptz '2026-11-20 04:40:00+00'
       AND event_timestamp < timestamptz '2026-11-20 04:45:00+00'
       AND rule_level = 7
   );"
