# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 222 — Chapter 2: Integration Tests
# Run on: LXC401
# Script 1 of chapter 2 in this part

cat > /usr/local/libexec/firewall-executor-test/test_executor_inspect_integration.py <<'PY'
import contextlib
import io
import json
import runpy
import sys
import time
import types
import unittest
import uuid
from pathlib import Path
from unittest.mock import patch

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

import firewall_inspect_signing as signing


EXECUTOR = str(Path(__file__).with_name("firewall-executor-test"))
OPERATION_ID = str(uuid.uuid4())
CLAIM_ID = str(uuid.uuid4())
DIGEST = "a" * 64
NONCE = "c" * 64
KEY_ID = "lxc401-inspect-ed25519-v1"


class FakeStdin:
    def __init__(self, data):
        self.buffer = io.BytesIO(data)

    def isatty(self):
        return False


class InspectIntegrationTests(unittest.TestCase):
    def setUp(self):
        self.private_key = Ed25519PrivateKey.generate()
        now = int(time.time())
        self.record = {
            "operation_id": OPERATION_ID,
            "ip": "8.8.8.8",
            "status": "authorized",
            "expires_at": now + 600,
            "request_digest": DIGEST,
            "claim": {
                "claim_id": CLAIM_ID,
                "claimed_at": now - 10,
                "lease_expires_at": now + 300,
            },
        }
        self.snapshot = {
            "snapshot_id": "isolated-snapshot-1",
            "captured_at": "2026-12-19T00:00:00Z",
            "raw_sha256": "b" * 64,
            "target_ip": "8.8.8.8",
            "installed": False,
            "set_present": False,
            "set_attributes": None,
            "rule_present": False,
            "rule_handle": None,
            "rule_ruleset_array_position": None,
            "established_ruleset_array_position": None,
            "membership": False,
            "remaining_seconds": None,
            "effective_blocked": None,
            "mutated": False,
        }
        self.inspect_calls = []

    def invoke(self, request, key_available=True):
        db = types.ModuleType("firewall_authorization_db")
        class RegistrationError(Exception):
            pass
        db.AuthorizationRegistrationError = RegistrationError
        db.lookup_execution_claim = lambda operation_id, digest: self.record

        nft = types.ModuleType("firewall_nftables")
        class FirewallError(Exception):
            pass
        nft.FirewallError = FirewallError
        def inspect_snapshot(ip):
            self.inspect_calls.append(ip)
            return self.snapshot
        nft.inspect_snapshot = inspect_snapshot

        stdout = io.StringIO()
        stdin = FakeStdin(json.dumps(request).encode())
        loader = (
            patch.object(signing, "load_private_key", return_value=self.private_key)
            if key_available else
            patch.object(signing, "load_private_key", side_effect=signing.InspectSignatureError("missing"))
        )
        with patch.dict(sys.modules, {
            "firewall_authorization_db": db,
            "firewall_nftables": nft,
        }), patch("sys.stdin", stdin), patch("sys.argv", [EXECUTOR]), \
             contextlib.redirect_stdout(stdout), loader:
            try:
                runpy.run_path(EXECUTOR, run_name="__main__")
            except SystemExit as exc:
                exit_code = exc.code
            else:
                exit_code = 0
        return exit_code, json.loads(stdout.getvalue())

    def request(self):
        return {
            "action": "inspect",
            "operation_id": OPERATION_ID,
            "request_digest": DIGEST,
            "claim_id": CLAIM_ID,
            "nonce": NONCE,
        }

    def test_valid_claim_returns_verifiable_signed_evidence(self):
        code, result = self.invoke(self.request())
        self.assertEqual(code, 0)
        self.assertTrue(result["ok"])
        self.assertFalse(result["mutated"])
        payload = signing.verify_envelope(
            result["evidence"],
            self.private_key.public_key(),
            KEY_ID,
            {
                "operation_id": OPERATION_ID,
                "request_digest": DIGEST,
                "claim_id": CLAIM_ID,
                "nonce": NONCE,
            },
        )
        self.assertFalse(payload["mutated"])
        self.assertIsNone(payload["effective_blocked"])
        self.assertEqual(payload["claim_state"], "active")

    def test_claim_id_mismatch_rejected_before_firewall_inspection(self):
        request = self.request()
        request["claim_id"] = str(uuid.uuid4())
        code, result = self.invoke(request)
        self.assertEqual(code, 0)
        self.assertEqual(result["error"], "claim_binding_mismatch")
        self.assertEqual(self.inspect_calls, [])

    def test_invalid_nonce_rejected(self):
        request = self.request()
        request["nonce"] = "NOT-A-VALID-NONCE"
        code, result = self.invoke(request)
        self.assertEqual(code, 2)
        self.assertEqual(result["error"], "invalid_inspect_binding")
        self.assertEqual(self.inspect_calls, [])

    def test_missing_signing_key_fails_closed(self):
        code, result = self.invoke(self.request(), key_available=False)
        self.assertEqual(code, 4)
        self.assertEqual(result["error"], "inspect_signing_failed")
        self.assertNotIn("evidence", result)


if __name__ == "__main__":
    unittest.main()
PY
