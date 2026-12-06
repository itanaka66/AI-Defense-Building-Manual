pct exec 109 -- bash -c '
for i in 1 2 3 4 5; do
  printf "{\"timestamp\":\"2026-11-18 15:34:%02d JST\",\"event\":\"POSTGRESQL_AUTH_FAILURE\"}\n" "$i" \
    >> /var/log/postgresql-wazuh/events.log
done

echo "===== SYNTHETIC TEST EVENTS ====="
tail -n 5 /var/log/postgresql-wazuh/events.log
'
