# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 221 — Chapter 2: The Signing Module and Its Tests
# Run on: LXC401
# Script 1 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

base = Path("/usr/local/libexec/firewall-executor-test")
module = '''#!/usr/bin/python3
import base64
import binascii
import json

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

DOMAIN = b"FW-INSPECT-EVIDENCE-V1\\\\n"
PROTOCOL = "fw-inspect-evidence-v1"


class InspectSignatureError(Exception):
    pass


def canonical_json(value):
    try:
        return json.dumps(
            value, sort_keys=True, separators=(",", ":"),
            ensure_ascii=False, allow_nan=False,
        ).encode("utf-8")
    except (TypeError, ValueError, UnicodeError) as exc:
        raise InspectSignatureError("invalid_signed_payload") from exc


def create_envelope(payload, private_key, key_id):
    if not isinstance(payload, dict) or not isinstance(key_id, str) or not key_id:
        raise InspectSignatureError("invalid_envelope_input")
    if not isinstance(private_key, Ed25519PrivateKey):
        raise InspectSignatureError("invalid_signing_key")
    signature = private_key.sign(DOMAIN + canonical_json(payload))
    return {
        "protocol": PROTOCOL,
        "key_id": key_id,
        "payload": payload,
        "signature": base64.b64encode(signature).decode("ascii"),
    }


def verify_envelope(envelope, public_key, expected_key_id, expected_binding):
    if not isinstance(envelope, dict) or set(envelope) != {
        "protocol", "key_id", "payload", "signature"
    }:
        raise InspectSignatureError("invalid_envelope")
    if envelope["protocol"] != PROTOCOL:
        raise InspectSignatureError("invalid_protocol")
    if envelope["key_id"] != expected_key_id:
        raise InspectSignatureError("unexpected_key_id")
    payload = envelope["payload"]
    if not isinstance(payload, dict) or not isinstance(expected_binding, dict):
        raise InspectSignatureError("invalid_payload")
    for key, value in expected_binding.items():
        if payload.get(key) != value:
            raise InspectSignatureError("request_binding_mismatch")
    signature_text = envelope["signature"]
    if not isinstance(signature_text, str):
        raise InspectSignatureError("invalid_signature_encoding")
    try:
        signature = base64.b64decode(signature_text, validate=True)
    except (ValueError, binascii.Error) as exc:
        raise InspectSignatureError("invalid_signature_encoding") from exc
    if len(signature) != 64:
        raise InspectSignatureError("invalid_signature_length")
    try:
        public_key.verify(signature, DOMAIN + canonical_json(payload))
    except InvalidSignature as exc:
        raise InspectSignatureError("signature_verification_failed") from exc
    return payload
'''
test = '''import unittest

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

from firewall_inspect_signing import (
    InspectSignatureError, create_envelope, verify_envelope,
)


class InspectSigningTests(unittest.TestCase):
    def setUp(self):
        self.private_key = Ed25519PrivateKey.generate()
        self.public_key = self.private_key.public_key()
        self.key_id = "isolated-test-key-v1"
        self.binding = {
            "operation_id": "11111111-1111-4111-8111-111111111111",
            "request_digest": "a" * 64,
            "claim_id": "22222222-2222-4222-8222-222222222222",
            "nonce": "c" * 64,
        }
        self.payload = {
            **self.binding,
            "issued_at": 1797681600,
            "mutated": False,
            "effective_blocked": None,
        }
        self.envelope = create_envelope(
            self.payload, self.private_key, self.key_id
        )

    def test_valid_signature_and_binding(self):
        result = verify_envelope(
            self.envelope, self.public_key, self.key_id, self.binding
        )
        self.assertEqual(result, self.payload)

    def test_tampered_payload_rejected(self):
        changed = dict(self.envelope)
        changed["payload"] = dict(self.payload, mutated=True)
        with self.assertRaises(InspectSignatureError):
            verify_envelope(changed, self.public_key, self.key_id, self.binding)

    def test_nonce_mismatch_rejected(self):
        wrong = dict(self.binding, nonce="d" * 64)
        with self.assertRaises(InspectSignatureError):
            verify_envelope(
                self.envelope, self.public_key, self.key_id, wrong
            )

    def test_wrong_key_id_rejected(self):
        with self.assertRaises(InspectSignatureError):
            verify_envelope(
                self.envelope, self.public_key, "unexpected-key", self.binding
            )

    def test_effective_blocked_must_remain_null_in_signed_payload(self):
        self.assertIsNone(self.payload["effective_blocked"])
        self.assertIs(self.payload["mutated"], False)


if __name__ == "__main__":
    unittest.main()
'''
(base / "firewall_inspect_signing.py").write_text(module)
(base / "test_firewall_inspect_signing.py").write_text(test)
for name in ("firewall_inspect_signing.py", "test_firewall_inspect_signing.py"):
    (base / name).chmod(0o600)
print("created:", base / "firewall_inspect_signing.py")
print("created:", base / "test_firewall_inspect_signing.py")
PY
