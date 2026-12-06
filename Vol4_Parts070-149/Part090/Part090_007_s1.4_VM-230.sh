cd /opt/ai-defense-manager

echo "===== MARK SENT IMPLEMENTATION ====="
sed -n '165,245p' app/services/notification_outbox.py

echo
echo "===== CLAIM LEASE IMPLEMENTATION ====="
sed -n '105,175p' app/services/notification_outbox.py

echo
echo "===== LEASE AND WORKER TEST REFERENCES ====="
grep -R -nE 'lease_seconds|mark_notification_sent|stale_lease|run_notification_worker' \
  tests/test_notification_outbox.py \
  tests/test_notification_worker.py \
  tests/test_notification_outbox_integration.py \
  app/services/notification_outbox.py \
  app/services/notification_worker.py
