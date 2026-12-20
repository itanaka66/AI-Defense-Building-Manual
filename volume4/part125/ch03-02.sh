# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 125 — Chapter 3: Making the Lease 180 Seconds
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the 180-second lease setting with a regression test
# Changes: only the shadow's tests/test_notification_worker.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a tests/test_notification_worker.py \
  /var/tmp/test_notification_worker.py.before_lease_assertion

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_worker.py")
source = path.read_text()

needle = '''        send.assert_called_once()
        mark_sent.assert_called_once()
'''

replacement = '''        send.assert_called_once()
        mark_sent.assert_called_once()
        self.assertEqual(claim.call_args.kwargs["lease_seconds"], 180)
'''

if source.count(needle) != 1:
    raise SystemExit("Expected assertion location not found uniquely")

path.write_text(source.replace(needle, replacement, 1))
print("LEASE_180_ASSERTION_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker -v
