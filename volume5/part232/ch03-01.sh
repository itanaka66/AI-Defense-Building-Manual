# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 232 — Chapter 3: Invalid Strings in the Sending Process
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_firewall_authorization_transport.py")
s = p.read_text()

replacements = [
    (
        '    def test_rejects_empty_or_oversized_token(self):\n',
        '''    def test_rejects_invalid_unicode_token(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            transport._token_expiry(chr(0xD800))

'''
    ),
    (
        '    def test_rejects_missing_block_expiry(self):\n',
        '''    def test_rejects_invalid_unicode_block_expiry_token(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            transport._token_block_expiry(chr(0xD800))

'''
    ),
    (
        '    def test_rejects_invalid_jti(self):\n',
        '''    def test_rejects_invalid_unicode_jti_token(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            transport._token_jti(chr(0xD800))

'''
    ),
    (
        '    @patch.object(transport.subprocess, "run")\n    def test_nonzero_exit_is_rejected(self, run):\n',
        '''    @patch.object(transport.subprocess, "run")
    def test_invalid_unicode_token_is_rejected_before_ssh(self, run):
        record = dict(self.record)
        record["token"] = chr(0xD800)

        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            transport._send_record(record)

        run.assert_not_called()

'''
    ),
]

for needle, addition in replacements:
    if s.count(needle) != 1:
        raise SystemExit(f"Unexpected insertion point: {needle.splitlines()[-1]}")
    s = s.replace(needle, addition + needle, 1)

p.write_text(s)
print("AUTHORIZATION_TOKEN_UTF8_TESTS_ADDED")
PY
