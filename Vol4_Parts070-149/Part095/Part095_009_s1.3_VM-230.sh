cd /opt/ai-defense-manager

echo "===== EXECUTION SCHEMA MIGRATION ====="
sed -n '1,180p' app/services/execution_gateway.py

echo
echo "===== MIGRATION TESTS ====="
grep -R -n -E 'migrate_execution_schema|execution_records_new|legacy|migration' \
  tests | head -100
