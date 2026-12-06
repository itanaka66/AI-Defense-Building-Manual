sudo -u postgres psql -X -d security_workbench -c "
SELECT
    has_schema_privilege('dbadmin', 'incident', 'USAGE')
        AS schema_usage,
    has_table_privilege(
        'dbadmin',
        'incident.alert_events',
        'SELECT'
    ) AS alert_events_select;
"
