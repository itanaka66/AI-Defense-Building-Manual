echo "=== ALERT EVENTS TABLE ==="
runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
"SELECT column_name, data_type, is_nullable
 FROM information_schema.columns
 WHERE table_schema = 'incident'
   AND table_name = 'alert_events'
 ORDER BY ordinal_position;"

echo
echo "=== COLLECTOR TABLE PRIVILEGES ==="
runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
"SELECT grantee, privilege_type
 FROM information_schema.role_table_grants
 WHERE table_schema = 'incident'
   AND table_name = 'alert_events'
   AND grantee = 'wazuh_collector'
 ORDER BY privilege_type;"
