# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 173 — Chapter 2: Tests
# Section: 2.2 Integration Tests
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
import shutil

p = Path("tests/test_firewall_authorization_transport_integration.py")
s = p.read_text()
old = """TOKEN = json.dumps({"payload": {"token_expires_at": 2000000000}, "signature": "test-signature"}, separators=(",", ":"))"""
new = """TOKEN = json.dumps({"payload": {"token_expires_at": 2000000000, "block_expires_at": 1797033900}, "signature": "test-signature"}, separators=(",", ":"))"""
if s.count(old) != 1:
    raise SystemExit(f"ABORT: TOKEN definition count={s.count(old)}")
old_expired = """{"payload": {"token_expires_at": 1000}, "signature": "test-signature"}"""
new_expired = """{"payload": {"token_expires_at": 1000, "block_expires_at": 1797033900}, "signature": "test-signature"}"""
if s.count(old_expired) != 1:
    raise SystemExit(f"ABORT: expired token count={s.count(old_expired)}")
backup = p.with_name(p.name + ".pre-block-expiry-binding")
if not backup.exists():
    shutil.copy2(p, backup)
s = s.replace(old, new, 1).replace(old_expired, new_expired, 1)
p.write_text(s)
print("INTEGRATION_TEST_FIX_APPLIED")
print("BACKUP", backup)
'
