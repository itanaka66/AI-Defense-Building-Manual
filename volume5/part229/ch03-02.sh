# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 229 — Chapter 3: Fixing the Tests
# Run on: VM 230
# Script 2 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/opt/ai-defense-manager/tests/test_firewall_authorization_transport.py")
text = path.read_text()

anchor = '''                    transport._verify_token_record(
                        token,
                        operation_id=OPERATION_ID,
                        request_digest=DIGEST,
                        expected_jti=JTI,
                    )


class TestFirewallAuthorizationLookupSSHTransport(unittest.TestCase):
'''
addition = '''                    transport._verify_token_record(
                        token,
                        operation_id=OPERATION_ID,
                        request_digest=DIGEST,
                        expected_jti=JTI,
                    )

    def verify(self, token, digest=DIGEST):
        return transport._verify_token_record(
            token,
            operation_id=OPERATION_ID,
            request_digest=digest,
            expected_jti=JTI,
        )

    def test_accepts_valid_ed25519_signature(self):
        self.assertEqual(self.verify(TOKEN), PAYLOAD)

    def test_rejects_tampered_payload_with_matching_digest(self):
        import hashlib

        payload = dict(PAYLOAD)
        payload["block_expires_at"] = 201
        canonical = json.dumps(
            payload, sort_keys=True, separators=(",", ":"),
            ensure_ascii=False, allow_nan=False,
        ).encode("utf-8")
        digest = hashlib.sha256(canonical).hexdigest()
        token = json.dumps(
            {"payload": payload, "signature": base64.b64encode(_SIGNATURE).decode("ascii")},
            sort_keys=True, separators=(",", ":"), ensure_ascii=False,
        )
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(token, digest)

    def test_rejects_tampered_signature(self):
        signature = bytearray(_SIGNATURE)
        signature[0] ^= 1
        token = json.dumps(
            {"payload": PAYLOAD, "signature": base64.b64encode(signature).decode("ascii")},
            sort_keys=True, separators=(",", ":"), ensure_ascii=False,
        )
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(token)

    def test_rejects_signature_from_different_public_key(self):
        other_key = Ed25519PrivateKey.from_private_bytes(bytes(reversed(range(32))))
        other_path = os.path.join(_TEST_KEY_DIR.name, "other.pub")
        with open(other_path, "wb") as key_file:
            key_file.write(base64.b64encode(
                other_key.public_key().public_bytes(
                    encoding=serialization.Encoding.Raw,
                    format=serialization.PublicFormat.Raw,
                )
            ) + b"\\\\n")
        os.chmod(other_path, 0o644)
        with patch.object(
            transport.settings,
            "firewall_authorization_public_key_file",
            other_path,
        ):
            with self.assertRaises(transport.FirewallAuthorizationTransportError):
                self.verify(TOKEN)

    def test_rejects_request_digest_mismatch(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(TOKEN, "0" * 64)


class TestFirewallAuthorizationLookupSSHTransport(unittest.TestCase):
'''
if text.count(anchor) != 1:
    raise SystemExit("Change aborted: insertion point for the signature tests is not unique")

path.write_text(text.replace(anchor, addition, 1))
print("signature tests: valid, tampered payload, tampered signature, wrong key, digest mismatch added")
PY
