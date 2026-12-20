# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 9: Checking and Fixing the DB Insert
# Section: 9.1 Checking the Table Privileges
# Run on: security-core VM 220 (root)
# Script 1 of chapter 9 in this part

sudo -u wazuh-collector env \
  PGHOST=postgresql.neomedia.mydns.jp \
  PGHOSTADDR=192.168.0.151 \
  PGPORT=5432 \
  PGDATABASE=security_workbench \
  PGUSER=wazuh_collector \
  PGSSLMODE=verify-full \
  PGSSLROOTCERT=/etc/ssl/certs/postgresql-server-ca.pem \
  PGPASSFILE=/etc/wazuh-collector/.pgpass \
  psql -X -w -c "
SELECT
    current_user,
    current_database(),
    has_schema_privilege(current_user, 'incident', 'USAGE')
        AS schema_usage,
    has_table_privilege(
        current_user,
        'incident.alert_events',
        'INSERT'
    ) AS table_insert,
    has_table_privilege(
        current_user,
        'incident.alert_events',
        'SELECT'
    ) AS table_select;
"
