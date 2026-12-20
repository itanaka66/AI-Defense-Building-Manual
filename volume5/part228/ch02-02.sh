# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 228 — Chapter 2: Production Executor Tests
# Run on: LXC401
# Script 2 of chapter 2 in this part

cat > /usr/local/libexec/firewall-executor-test/test_executor_production_inspect.py <<'PY'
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

EXECUTOR = "/usr/local/libexec/firewall-executor"
KEY_ID = "lxc401-inspect-ed25519-v1"
OPERATION_ID = str(uuid.uuid4())
CLAIM_ID = str(uuid.uuid4())
DIGEST = "a" * 64
NONCE = "c" * 64


class FakeStdin:
    def __init__(self, data):
        self.buffer = io.BytesIO(data)

    def isatty(self):
        return False


class TestProductionExecutorInspect(unittest.TestCase):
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
            "snapshot_id": "isolated-production-executor-test",
            "captured_at": "2026-12-19T00:00:00+00:00",
            "raw_sha256": "b" * 64,
            "target_ip": "8.8.8.8",
            "installed": True,
            "set_present": True,
            "set_attributes": {"type": "ipv4_addr"},
            "rule_present": True,
            "rule_handle": 10,
            "rule_ruleset_array_position": 1,
            "established_ruleset_array_position": 2,
            "membership": True,
            "remaining_seconds": 120,
            "effective_blocked": None,
            "mutated": False,
        }
        self.snapshot_calls = []

    def request(self):
        return {
            "action": "inspect",
            "operation_id": OPERATION_ID,
            "request_digest": DIGEST,
            "claim_id": CLAIM_ID,
            "nonce": NONCE,
        }

    def invoke(self, snapshot=None, key_available=True, claim=None):
        db = types.ModuleType("firewall_authorization_db")

        class RegistrationError(Exception):
            pass

        db.AuthorizationRegistrationError = RegistrationError
        db.lookup_execution_claim = lambda operation_id, digest: self.record

        snapshot_module = types.ModuleType("firewall_inspect_snapshot")

        class FirewallError(Exception):
            pass

        snapshot_module.FirewallError = FirewallError

        def inspect_snapshot(ip):
            self.snapshot_calls.append(ip)
            if isinstance(snapshot, Exception):
                raise snapshot
            return snapshot

        snapshot_module.inspect_snapshot = inspect_snapshot

        if claim is not None:
            self.record["claim"] = claim

        stdout = io.StringIO()
        stdin = FakeStdin(json.dumps(self.request()).encode())
        key_patch = (
            patch.object(
                signing, "load_private_key",
                return_value=self.private_key,
            )
            if key_available else
            patch.object(
                signing, "load_private_key",
                side_effect=signing.InspectSignatureError("missing"),
            )
        )

        with patch.dict(sys.modules, {
            "firewall_authorization_db": db,
            "firewall_inspect_snapshot": snapshot_module,
        }), patch("sys.stdin", stdin), patch("sys.argv", [EXECUTOR]), \
             contextlib.redirect_stdout(stdout), key_patch:
            try:
                runpy.run_path(EXECUTOR, run_name="__main__")
            except SystemExit as exc:
                code = exc.code
            else:
                code = 0

        return code, json.loads(stdout.getvalue())

    def verify(self, result):
        return signing.verify_envelope(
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

    def test_set_absent_omits_remaining_seconds_and_candidate_is_none(self):
        snapshot = dict(self.snapshot)
        snapshot.update({
            "installed": False,
            "set_present": False,
            "rule_present": False,
            "membership": False,
            "remaining_seconds": None,
        })
        code, result = self.invoke(snapshot=snapshot)

        self.assertEqual(code, 0)
        payload = self.verify(result)
        self.assertEqual(payload["firewall_state"], "set_absent")
        self.assertFalse(payload["set_membership"])
        self.assertIsNone(payload["candidate_drop_rule"])
        self.assertNotIn("remaining_seconds", payload)
        self.assertFalse(payload["mutated"])

    def test_set_present_active_membership_is_signed(self):
        code, result = self.invoke(snapshot=dict(self.snapshot))

        self.assertEqual(code, 0)
        payload = self.verify(result)
        self.assertEqual(payload["firewall_state"], "set_present")
        self.assertTrue(payload["set_membership"])
        self.assertTrue(payload["candidate_drop_rule"])
        self.assertEqual(payload["remaining_seconds"], 120)
        self.assertTrue(payload["snapshot"]["membership"])

    def test_set_present_without_target_has_false_membership(self):
        snapshot = dict(self.snapshot)
        snapshot.update({"membership": False, "remaining_seconds": None})
        code, result = self.invoke(snapshot=snapshot)

        self.assertEqual(code, 0)
        payload = self.verify(result)
        self.assertFalse(payload["set_membership"])
        self.assertIsNone(payload["remaining_seconds"])
        self.assertFalse(payload["snapshot"]["membership"])

    def test_zero_seconds_is_not_active_membership(self):
        snapshot = dict(self.snapshot)
        snapshot.update({"membership": True, "remaining_seconds": 0})
        code, result = self.invoke(snapshot=snapshot)

        self.assertEqual(code, 0)
        payload = self.verify(result)
        self.assertFalse(payload["set_membership"])
        self.assertEqual(payload["remaining_seconds"], 0)
        self.assertFalse(payload["snapshot"]["membership"])

    def test_claim_mismatch_rejected_before_snapshot(self):
        request = self.request()
        request["claim_id"] = str(uuid.uuid4())

        db = types.ModuleType("firewall_authorization_db")

        class RegistrationError(Exception):
            pass

        db.AuthorizationRegistrationError = RegistrationError
        db.lookup_execution_claim = lambda operation_id, digest: self.record

        stdout = io.StringIO()
        with patch.dict(sys.modules, {"firewall_authorization_db": db}), \
             patch("sys.stdin", FakeStdin(json.dumps(request).encode())), \
             patch("sys.argv", [EXECUTOR]), \
             contextlib.redirect_stdout(stdout):
            try:
                runpy.run_path(EXECUTOR, run_name="__main__")
            except SystemExit as exc:
                code = exc.code

        self.assertEqual(code, 4)
        self.assertEqual(
            json.loads(stdout.getvalue())["error"],
            "claim_binding_mismatch",
        )
        self.assertEqual(self.snapshot_calls, [])

    def test_missing_signing_key_fails_closed(self):
        code, result = self.invoke(
            snapshot=dict(self.snapshot),
            key_available=False,
        )
        self.assertEqual(code, 4)
        self.assertEqual(result["error"], "inspect_signing_failed")
        self.assertNotIn("evidence", result)

    def test_snapshot_exception_returns_failure(self):
        code, result = self.invoke(
            snapshot=RuntimeError("isolated snapshot failure"),
        )
        self.assertEqual(code, 4)
        self.assertEqual(result["error"], "nft_inspection_failed")
        self.assertNotIn("evidence", result)


if __name__ == "__main__":
    unittest.main()
PY
