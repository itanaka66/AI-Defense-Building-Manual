sudo -u postgres psql -X -d security_workbench -c "
SELECT
    has_database_privilege(
        'wazuh_collector',
        current_database(),
        'TEMP'
    ) AS can_create_temp_table,
    has_database_privilege(
        'wazuh_collector',
        current_database(),
        'CONNECT'
    ) AS can_connect;
"
