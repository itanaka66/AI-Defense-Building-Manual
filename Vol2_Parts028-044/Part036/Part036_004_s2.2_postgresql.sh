sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    current_user AS inspected_by,
    has_schema_privilege('wazuh_collector', 'incident', 'USAGE') AS schema_usage,
    has_table_privilege('wazuh_collector', 'incident.alert_events', 'INSERT') AS can_insert,
    has_table_privilege('wazuh_collector', 'incident.alert_events', 'SELECT') AS can_select,
    has_table_privilege('wazuh_collector', 'incident.alert_events', 'UPDATE') AS can_update,
    has_table_privilege('wazuh_collector', 'incident.alert_events', 'DELETE') AS can_delete;
"
