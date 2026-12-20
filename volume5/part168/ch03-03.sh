# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 168 — Chapter 3: Fixing the Sending Process
# Section: 3.2 Integration Tests
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

p = Path("tests/test_firewall_authorization_transport_integration.py")
s = p.read_text()

pairs = [
    ('{"selected": 1, "registered": 1, "failed": 0}',
     '{"selected": 1, "claimed": 1, "registered": 1, "expired": 0, "unknown": 0, "failed": 0}', 2),
    ('{"selected": 1, "registered": 0, "failed": 1}',
     '{"selected": 1, "claimed": 1, "registered": 0, "expired": 0, "unknown": 1, "failed": 1}', 2),
    ('{"selected": 0, "registered": 0, "failed": 0}',
     '{"selected": 0, "claimed": 0, "registered": 0, "expired": 0, "unknown": 0, "failed": 0}', 1),
    ('{"selected": 1, "registered": 0, "failed": 0}',
     '{"selected": 1, "claimed": 0, "registered": 0, "expired": 1, "unknown": 0, "failed": 0}', 2),
]
for old, new, count in pairs:
    found = s.count(old)
    if found != count:
        raise AssertionError(f"expected {count}, found {found}: {old}")
    s = s.replace(old, new)

marker = "def test_token_expiring_before_ssh_is_marked_expired_without_ssh"
start = s.index(marker)
old = '{"selected": 1, "claimed": 0, "registered": 0, "expired": 1, "unknown": 0, "failed": 0}'
new = '{"selected": 1, "claimed": 1, "registered": 0, "expired": 1, "unknown": 0, "failed": 0}'
tail = s[start:]
if tail.count(old) != 1:
    raise AssertionError("SSH-expiry expectation mismatch")
s = s[:start] + tail.replace(old, new, 1)

s = s.replace("test_timeout_keeps_record_pending", "test_timeout_keeps_record_unknown_and_never_retries")
s = s.replace("test_invalid_response_keeps_record_pending", "test_invalid_response_keeps_record_unknown_and_never_retries")

old = 'self.assertEqual(record["status"], "pending")\n        self.assertEqual(record["token"], TOKEN)\n        self.assertIsNone(record["registered_at"])'
new = 'self.assertEqual(record["status"], "unknown")\n        self.assertEqual(record["token"], TOKEN)\n        self.assertIsNone(record["registered_at"])\n        second = transport.send_pending_authorizations()\n        self.assertEqual(second["selected"], 0)\n        self.assertEqual(run.call_count, 1)'
if s.count(old) != 2:
    raise AssertionError(f"expected two pending-state blocks, found {s.count(old)}")
s = s.replace(old, new)

p.write_text(s)
print("UPDATED integration tests")
PY
