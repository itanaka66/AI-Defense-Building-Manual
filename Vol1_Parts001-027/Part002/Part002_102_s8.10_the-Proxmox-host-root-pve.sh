pct exec 109 -- bash -c '
for i in 1 2 3 4 5; do
    echo "===== FINAL AUTH FAILURE TEST $i ====="
    PGPASSWORD="Wazuh-Invalid-Test-Only-2026" \
    psql -h 127.0.0.1 -p 5432 -U agent -d agent_memory \
      -c "SELECT 1;" >/dev/null 2>&1 || true
    sleep 1
done

echo "===== TEST COMPLETED ====="
'
