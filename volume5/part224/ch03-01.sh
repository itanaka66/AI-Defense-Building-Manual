# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 224 — Chapter 3: Unit Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

cat > /opt/ai-defense-manager/tests/test_firewall_inspect_evidence.py <<'PY'
import base64
import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

from app.services import firewall_inspect_evidence as verifier


class TestFirewallInspectEvidence(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(prefix="inspect-evidence-test-")
        self.key_path = Path(self.temp_dir.name) / "public.pem"
        self.private_key = Ed25519PrivateKey.generate()
        public_pem = self.private_key.public_key().public_bytes(
            serialization.Encoding.PEM,
            serialization.PublicFormat.SubjectPublicKeyInfo,
        )
        self.key_path.write_bytes(public_pem)
        self.key_path.chmod(0o644)
        self.path_patch = patch.object(
            verifier.settings,
            "firewall_evidence_public_key_file",
            str(self.key_path),
        )
        self.path_patch.start()
        self.operation_id = "11111111-1111-4111-8111-111111111111"
        self.request_digest = "a" * 64
        self.claim_id = "22222222-2222-4222-8222-222222222222"
        self.nonce = "b" * 64
        self.now = 1800000000

    def tearDown(self):
        self.path_patch.stop()
        self.temp_dir.cleanup()

    def make_payload(self):
        return {
            "operation_id": self.operation_id,
            "request_digest": self.request_digest,
            "claim_id": self.claim_id,
            "nonce": self.nonce,
            "issued_at": self.now,
            "authorization": {
                "operation_id": self.operation_id,
                "request_digest": self.request_digest,
                "claim": {"claim_id": self.claim_id},
            },
            "mutated": False,
            "effective_blocked": None,
        }

    def make_envelope(self, payload):
        canonical = json.dumps(
            payload,
            sort_keys=True,
            separators=(",", ":"),
            ensure_ascii=False,
            allow_nan=False,
        ).encode("utf-8")
        signature = self.private_key.sign(verifier.DOMAIN + canonical)
        return {
            "protocol": verifier.PROTOCOL,
            "key_id": verifier.EXPECTED_KEY_ID,
            "payload": payload,
            "signature": base64.b64encode(signature).decode("ascii"),
        }

    def make_response(self, payload=None):
        envelope = self.make_envelope(payload or self.make_payload())
        return json.dumps({
            "ok": True,
            "action": "inspect",
            "evidence": envelope,
            "mutated": False,
        }).encode("utf-8")

    def verify(self, raw=None, **overrides):
        args = {
            "operation_id": self.operation_id,
            "request_digest": self.request_digest,
            "claim_id": self.claim_id,
            "nonce": self.nonce,
            "now": self.now,
        }
        args.update(overrides)
        return verifier.verify_inspect_json(
            self.make_response() if raw is None else raw,
            **args,
        )

    def test_accepts_valid_signed_inspect_response(self):
        payload = self.verify()
        self.assertEqual(payload["operation_id"], self.operation_id)
        self.assertIs(payload["mutated"], False)

    def test_rejects_tampered_payload(self):
        payload = self.make_payload()
        payload["mutated"] = True
        raw = self.make_response(payload)
        with self.assertRaises(verifier.FirewallInspectEvidenceError):
            self.verify(raw)

    def test_rejects_nonce_mismatch(self):
        with self.assertRaises(verifier.FirewallInspectEvidenceError):
            self.verify(nonce="c" * 64)

    def test_rejects_expired_evidence(self):
        payload = self.make_payload()
        payload["issued_at"] = self.now - verifier.MAX_EVIDENCE_AGE_SECONDS - 1
        with self.assertRaises(verifier.FirewallInspectEvidenceError):
            self.verify(self.make_response(payload))

    def test_rejects_duplicate_json_keys(self):
        raw = (
            b'{"ok":true,"ok":true,"action":"inspect",'
            b'"evidence":{},"mutated":false}'
        )
        with self.assertRaises(verifier.FirewallInspectEvidenceError):
            self.verify(raw)

    def test_rejects_public_key_with_wrong_permissions(self):
        self.key_path.chmod(0o600)
        with self.assertRaises(verifier.FirewallInspectEvidenceError):
            self.verify()


if __name__ == "__main__":
    unittest.main()
PY
