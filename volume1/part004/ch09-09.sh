# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 9: Exception Handling for File Operations and Final Checks
# Section: 9.4 Checking the Unique Constraint
# Run on: security-core VM 220 (root)
# Script 9 of chapter 9 in this part

sudo -u wazuh-collector env \
  PGPASSFILE=/etc/wazuh-collector/.pgpass \
  psql "host=postgresql.neomedia.mydns.jp hostaddr=192.168.0.151 dbname=security_workbench user=wazuh_collector sslmode=verify-full sslrootcert=/etc/ssl/certs/postgresql-server-ca.pem" \
  -c "SELECT indexname, indexdef FROM pg_indexes WHERE schemaname='incident' AND tablename='alert_events';"
