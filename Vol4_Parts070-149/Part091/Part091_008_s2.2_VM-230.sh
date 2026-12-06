cd /opt/ai-defense-manager

echo "===== CONFIGURATION ====="
sed -n '1,65p' app/core/config.py

echo
echo "===== WORKER TESTS ====="
sed -n '1,240p' tests/test_notification_worker.py

echo
echo "===== WORKER SMTP CALL REFERENCES ====="
grep -RIn 'send_notification(' app tests --include='*.py'
