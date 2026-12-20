# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 173 — Chapter 2: Tests
# Section: 2.1 Unit Tests
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
p = Path("tests/test_firewall_authorization_transport.py")
s = p.read_text()
old = "        lookups = MagicMock(return_value=self.remote_response(200))"
new = "        lookups = MagicMock(return_value=self.remote_response(1797033900))"
if s.count(old) != 1:
    raise SystemExit(f"ABORT: expected exactly one match, found {s.count(old)}")
p.write_text(s.replace(old, new, 1))
print("TEST_FIX_APPLIED")
'
