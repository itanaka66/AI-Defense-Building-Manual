# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 8: Measuring the Ingestion Delay Again
# Section: 8.1 Preparing a Role for Aggregation
# Run on: LXC 109 postgresql (root)
# Script 4 of chapter 8 in this part

sudo -u postgres psql -X -d security_workbench -c "
SELECT
    has_schema_privilege('dbadmin', 'incident', 'USAGE')
        AS schema_usage,
    has_table_privilege(
        'dbadmin', 'incident.alert_events', 'SELECT'
    ) AS can_select,
    has_table_privilege(
        'dbadmin', 'incident.alert_events', 'INSERT'
    ) AS can_insert,
    has_table_privilege(
        'dbadmin', 'incident.alert_events', 'UPDATE'
    ) AS can_update,
    has_table_privilege(
        'dbadmin', 'incident.alert_events', 'DELETE'
    ) AS can_delete;
"
