# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 173 — Chapter 2: Tests
# Section: 2.1 Unit Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
import shutil

p = Path("tests/test_firewall_authorization_transport.py")
s = p.read_text()
original = s

replacements = [
("""            request_digest=DIGEST,
        )

    def test_accepts_exact_success_response""",
 """            request_digest=DIGEST,
            expected_block_expires_at=1797033900,
        )

    def test_accepts_exact_success_response"""),
("""            request_digest=DIGEST,
            authorization_jti=jti,
        )""",
 """            request_digest=DIGEST,
            authorization_jti=jti,
            expected_block_expires_at=1797033900,
        )"""),
("""        self.assertIs(result["mutated"], False)

    def test_rejects_duplicate_keys""",
 """        self.assertIs(result["mutated"], False)

    def test_rejects_mismatched_signed_block_expiry(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(valid_response(expires_at=1797033901))

    def test_rejects_duplicate_keys"""),
("""        self.assertEqual(result["authorization_jti"], "test-jti")

    def test_rejects_wrong_jti""",
 """        self.assertEqual(result["authorization_jti"], "test-jti")

    def test_rejects_mismatched_signed_block_expiry(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(self.response(expires_at=1797033901))

    def test_rejects_wrong_jti"""),
("""    def test_rejects_malformed_json_and_duplicate_keys(self):""",
 """    def test_reads_positive_integer_block_expiry(self):
        token = self.token({"block_expires_at": 1797033900})
        self.assertEqual(transport._token_block_expiry(token), 1797033900)

    def test_rejects_invalid_block_expiry(self):
        for expiry in (0, -1, True, 1000.0, "1000", None):
            with self.subTest(expiry=expiry):
                with self.assertRaises(transport.FirewallAuthorizationTransportError):
                    transport._token_block_expiry(
                        self.token({"block_expires_at": expiry})
                    )

    def test_rejects_missing_block_expiry(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            transport._token_block_expiry(self.token({"token_expires_at": 2000000000}))

    def test_rejects_malformed_json_and_duplicate_keys(self):"""),
("""            "token": json.dumps({"payload": {"token_expires_at": 2000000000}, "signature": "test-signature"}, separators=(",", ":")),""",
 """            "token": json.dumps({"payload": {"token_expires_at": 2000000000, "block_expires_at": 1797033900}, "signature": "test-signature"}, separators=(",", ":")),"""),
("""                    "payload": {"jti": self.jti},
                    "signature": "test-signature",""",
 """                    "payload": {"jti": self.jti, "block_expires_at": 1797033900},
                    "signature": "test-signature","""),
("""            "token": "test-token",
            "status": "unknown",""",
 """            "token": json.dumps({"payload": {"jti": "a" * 64, "block_expires_at": 200}, "signature": "test-signature"}, separators=(",", ":")),
            "status": "unknown","""),
("""                "token_expires_at": 2000,
                "jti": "a" * 64,""",
 """                "token_expires_at": 2000000000,
                "block_expires_at": 1797033900,
                "jti": "a" * 64,"""),
("""            token="stored-token",
            request_digest=DIGEST,""",
 """            token=json.dumps({"payload": {"jti": "a" * 64, "block_expires_at": 200}, "signature": "test-signature"}, separators=(",", ":")),
            request_digest=DIGEST,"""),
]

for old, new in replacements:
    count = s.count(old)
    if count != 1:
        raise SystemExit(f"ABORT: expected one occurrence, found {count}: {old[:90]!r}")
    s = s.replace(old, new, 1)

if s == original:
    raise SystemExit("ABORT: no changes generated")

backup = p.with_name(p.name + ".pre-block-expiry-binding")
if not backup.exists():
    shutil.copy2(p, backup)
p.write_text(s)
print("TEST_PATCH_APPLIED")
print("BACKUP", backup)
'
