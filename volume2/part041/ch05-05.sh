# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 41 — Chapter 5: Checking the Restored PostgreSQL
# Section: 5.4 Roles and Permissions
# Run on: pve
# Script 5 of chapter 5 in this part

echo "===== EFFECTIVE TABLE PRIVILEGES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
  "SELECT
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'SELECT') AS can_select,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'INSERT') AS can_insert,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'UPDATE') AS can_update,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'DELETE') AS can_delete,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'TRUNCATE') AS can_truncate,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'REFERENCES') AS can_references,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'TRIGGER') AS can_trigger;"

echo
echo "===== EFFECTIVE SCHEMA PRIVILEGES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
  "SELECT
     has_schema_privilege('wazuh_collector', 'incident', 'USAGE') AS can_use_schema,
     has_schema_privilege('wazuh_collector', 'incident', 'CREATE') AS can_create_in_schema;"

echo
echo "===== COLUMN-LEVEL PRIVILEGES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
  "SELECT table_schema, table_name, column_name, privilege_type
   FROM information_schema.column_privileges
   WHERE grantee = 'wazuh_collector'
   ORDER BY table_schema, table_name, column_name, privilege_type;"

echo
echo "===== EFFECTIVE PRIVILEGES ON ALL TABLES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
  "SELECT n.nspname AS schema_name, c.relname AS table_name,
          has_table_privilege('wazuh_collector', c.oid, 'SELECT') AS can_select,
          has_table_privilege('wazuh_collector', c.oid, 'INSERT') AS can_insert,
          has_table_privilege('wazuh_collector', c.oid, 'UPDATE') AS can_update,
          has_table_privilege('wazuh_collector', c.oid, 'DELETE') AS can_delete
   FROM pg_class c
   JOIN pg_namespace n ON n.oid = c.relnamespace
   WHERE c.relkind IN ('r','p')
     AND n.nspname NOT IN ('pg_catalog','information_schema')
   ORDER BY n.nspname, c.relname;"
