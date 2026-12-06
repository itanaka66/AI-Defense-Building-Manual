cd /opt/ai-defense-manager

echo "===== WORKER TESTS ====="
sed -n '1,240p' tests/test_notification_worker.py

echo
echo "===== OUTBOX INTEGRATION TESTS ====="
sed -n '1,260p' tests/test_notification_outbox_integration.py

echo
echo "===== OUTBOX API ====="
sed -n '1,300p' app/services/notification_outbox.py

echo
echo "===== CLI OPTIONS ====="
sed -n '1,180p' app/cli/notification_worker.py
