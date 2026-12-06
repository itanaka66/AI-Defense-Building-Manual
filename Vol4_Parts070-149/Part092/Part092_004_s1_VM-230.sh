cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration \
  -v
