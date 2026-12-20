# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 1: Building the Sending Component and the Worker
# Section: 1.4 Fixing How the Worker Handles Leases
# Run on: VM 230
# Script 9 of chapter 1 in this part

cd /opt/ai-defense-manager
set -e

echo "===== FIX TEST DECORATORS ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("tests/test_notification_worker.py")
s = p.read_text()

old = '''    @patch("app.services.notification_worker.send_notification")
    @patch(
        "app.services.notification_worker.mark_notification_sent",
        return_value=False,
    )
    @patch("app.services.notification_worker.send_notification")
    def test_unconfirmed_sent_is_not_counted_as_success(
        self, send, mark_sent
    ):
'''
new = '''    @patch(
        "app.services.notification_worker.mark_notification_sent",
        return_value=False,
    )
    @patch("app.services.notification_worker.send_notification")
    def test_unconfirmed_sent_is_not_counted_as_success(
        self, send, mark_sent
    ):
'''
if old not in s:
    raise SystemExit("Expected duplicate decorator block not found")
s = s.replace(old, new, 1)

old = '''    def test_empty_outbox_sends_nothing(self, send):
'''
new = '''    @patch("app.services.notification_worker.send_notification")
    def test_empty_outbox_sends_nothing(self, send):
'''
if old not in s:
    raise SystemExit("Empty outbox test definition not found")
s = s.replace(old, new, 1)

p.write_text(s)
print("TEST_DECORATORS_FIXED")
PY

echo
echo "===== VERIFY TEST SECTION ====="
/usr/bin/nl -ba tests/test_notification_worker.py | sed -n '88,125p'

echo
echo "===== RUN WORKER TESTS ====="
/opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_notification_worker -v
