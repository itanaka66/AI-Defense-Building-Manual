sudo -u wazuh-collector env \
  PGPASSFILE=/etc/wazuh-collector/.pgpass \
  psql "host=postgresql.neomedia.mydns.jp hostaddr=192.168.0.151 dbname=security_workbench user=wazuh_collector sslmode=verify-full sslrootcert=/etc/ssl/certs/postgresql-server-ca.pem" \
  -c "SELECT indexname, indexdef FROM pg_indexes WHERE schemaname='incident' AND tablename='alert_events';"
