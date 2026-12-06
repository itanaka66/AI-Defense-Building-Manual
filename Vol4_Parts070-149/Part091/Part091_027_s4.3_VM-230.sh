cd /opt/ai-defense-manager

echo "===== HISTORY INTEGRATION TEST ====="
sed -n '1,220p' tests/test_dependency_monitor_history_integration.py

echo
echo "===== OUTBOX INTEGRATION TEST ====="
sed -n '1,240p' tests/test_notification_outbox_integration.py

echo
echo "===== AUDIT LOG SCHEMA REFERENCES ====="
grep -R -n --exclude-dir=__pycache__ \
  -E 'CREATE TABLE.*audit_logs|CREATE TABLE IF NOT EXISTS audit_logs' \
  app tests

echo
echo "===== OUTBOX INITIALIZER REFERENCES ====="
grep -R -n --exclude-dir=__pycache__ \
  'initialize_notification_outbox' app tests
