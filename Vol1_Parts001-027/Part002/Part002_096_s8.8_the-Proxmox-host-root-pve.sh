pct exec 109 -- bash -c '
set +e

echo "===== BEFORE ====="
date -u
wc -l /var/log/postgresql-wazuh/events.log

echo
echo "===== CONTROLLED AUTH FAILURE ====="
PGPASSWORD="Wazuh-Invalid-Test-Only-2026" \
psql -h 127.0.0.1 -p 5432 -U agent -d agent_memory \
  -c "SELECT 1;" 2>&1

echo
echo "===== RECENT POSTGRESQL LOG ====="
tail -n 12 /var/log/postgresql/postgresql-17-main.log

echo
echo "===== RECENT SANITIZED EVENTS ====="
sleep 2
tail -n 8 /var/log/postgresql-wazuh/events.log
'
