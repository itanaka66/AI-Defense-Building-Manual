# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 164 — Chapter 2: The Sending Process
# Section: 2.3 Unit Tests
# Run on: VM 230
# Script 4 of chapter 2 in this part

cat > /opt/ai-defense-manager/tests/test_firewall_authorization_transport.py <<'PY'
import json
import subprocess
import unittest
from unittest.mock import patch

from app.services import firewall_authorization_transport as transport


OPERATION_ID = "11111111-1111-4111-8111-111111111111"
DIGEST = "b" * 64


def valid_response(**overrides):
    value = {
        "ok": True,
        "action": "authorize",
        "operation_id": OPERATION_ID,
        "status": "authorized",
        "expires_at": 1797033900,
        "request_digest": DIGEST,
        "mutated": False,
    }
    value.update(overrides)
    return json.dumps(value, separators=(",", ":")).encode("utf-8")


class TestFirewallAuthorizationResponse(unittest.TestCase):
    def verify(self, body):
        return transport._verify_response(
            body,
            operation_id=OPERATION_ID,
            request_digest=DIGEST,
        )

    def test_accepts_exact_success_response(self):
        result = json.loads(self.verify(valid_response()))
        self.assertEqual(result["operation_id"], OPERATION_ID)
        self.assertIs(result["mutated"], False)

    def test_rejects_duplicate_keys(self):
        body = (
            '{"ok":true,"ok":false,"action":"authorize",'
            f'"operation_id":"{OPERATION_ID}",'
            '"status":"authorized","expires_at":1797033900,'
            f'"request_digest":"{DIGEST}","mutated":false}}'
        ).encode()
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(body)

    def test_rejects_extra_fields(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(valid_response(extra="unexpected"))

    def test_rejects_missing_fields(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(b'{"ok":true}')

    def test_rejects_wrong_operation_id(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(valid_response(operation_id="99999999-9999-4999-8999-999999999999"))

    def test_rejects_wrong_digest(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(valid_response(request_digest="c" * 64))

    def test_rejects_mutated_true(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(valid_response(mutated=True))

    def test_rejects_integer_one_for_mutated(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(valid_response(mutated=1))

    def test_rejects_wrong_status(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(valid_response(status="active"))

    def test_rejects_non_integer_expiry(self):
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            self.verify(valid_response(expires_at="1797033900"))

    def test_rejects_invalid_json_and_constants(self):
        for body in (b"{", b'{"x":NaN}', b"\xff"):
            with self.subTest(body=body):
                with self.assertRaises(transport.FirewallAuthorizationTransportError):
                    self.verify(body)

    def test_rejects_empty_or_oversized_response(self):
        for body in (b"", b"x" * (transport.MAX_RESPONSE_BYTES + 1)):
            with self.subTest(size=len(body)):
                with self.assertRaises(transport.FirewallAuthorizationTransportError):
                    self.verify(body)


class TestFirewallAuthorizationSSHTransport(unittest.TestCase):
    def setUp(self):
        self.record = {
            "operation_id": OPERATION_ID,
            "request_digest": DIGEST,
            "token": "exact-stored-token",
        }

    @patch.object(transport.subprocess, "run")
    def test_sends_exact_stored_token_without_shell(self, run):
        run.return_value = subprocess.CompletedProcess(
            args=[],
            returncode=0,
            stdout=valid_response(),
            stderr=b"",
        )

        result = transport._send_record(self.record)

        self.assertEqual(json.loads(result)["operation_id"], OPERATION_ID)
        args, kwargs = run.call_args
        self.assertEqual(args[0], transport._ssh_arguments())
        self.assertFalse(kwargs["shell"])
        self.assertEqual(kwargs["timeout"], transport.SSH_TIMEOUT_SECONDS)
        self.assertEqual(
            json.loads(kwargs["input"]),
            {"action": "authorize", "token": "exact-stored-token"},
        )

    @patch.object(transport.subprocess, "run")
    def test_nonzero_exit_is_rejected(self, run):
        run.return_value = subprocess.CompletedProcess(
            args=[], returncode=2, stdout=valid_response(), stderr=b"rejected"
        )
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            transport._send_record(self.record)

    @patch.object(transport.subprocess, "run")
    def test_timeout_is_rejected(self, run):
        run.side_effect = subprocess.TimeoutExpired(
            cmd=transport.SSH_BINARY, timeout=transport.SSH_TIMEOUT_SECONDS
        )
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            transport._send_record(self.record)

    @patch.object(transport.subprocess, "run")
    def test_os_error_is_rejected(self, run):
        run.side_effect = OSError("ssh unavailable")
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            transport._send_record(self.record)


if __name__ == "__main__":
    unittest.main()
PY
