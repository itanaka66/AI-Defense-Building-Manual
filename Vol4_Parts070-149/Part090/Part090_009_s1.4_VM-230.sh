cd /opt/ai-defense-manager
set -e

echo "===== ADD LEASE CONFIRMATION TEST ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("tests/test_notification_worker.py")
s = p.read_text()
needle = '''    def test_empty_outbox_sends_nothing(self, send):
'''
insert = '''    @patch(
        "app.services.notification_worker.mark_notification_sent",
        return_value=False,
    )
    @patch("app.services.notification_worker.send_notification")
    def test_unconfirmed_sent_is_not_counted_as_success(
        self, send, mark_sent
    ):
        result = run_notification_worker(self.db)

        self.assertEqual(result["claimed"], 1)
        self.assertEqual(result["sent"], 0)
        self.assertEqual(result["unconfirmed"], 1)
        send.assert_called_once()
        mark_sent.assert_called_once()

'''
if "test_unconfirmed_sent_is_not_counted_as_success" not in s:
    if needle not in s:
        raise SystemExit("Test insertion point not found")
    p.write_text(s.replace(needle, insert + needle))
print("TEST_ADDED_OR_ALREADY_PRESENT")
PY

echo
echo "===== RUN WORKER TESTS ====="
/opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_notification_worker -v

echo
echo "===== RUN SMTP / OUTBOX REGRESSION TESTS ====="
/opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_smtp_notification \
  tests.test_notification_worker \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v
