# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 225 — Chapter 3: Unit Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-manager/tests/test_firewall_claim_transport.py")
s = p.read_text()
anchor = "\n\nclass TestSendPendingClaims(unittest.TestCase):\n"
addition = '''

class TestInspectClaimRecord(unittest.TestCase):
    @patch("app.services.firewall_claim_transport.verify_inspect_json")
    @patch("app.services.firewall_claim_transport.secrets.token_hex", return_value="b" * 64)
    @patch("app.services.firewall_claim_transport.subprocess.run")
    def test_sends_inspect_request_and_verifies_bindings(self, run, token_hex, verify):
        run.return_value = MagicMock(returncode=0, stdout=b'{"signed":"evidence"}', stderr=b"")
        verified_payload = {"operation_id": OPERATION_ID, "mutated": False}
        verify.return_value = verified_payload

        result = transport.inspect_claim_record(valid_record())

        self.assertIs(result, verified_payload)
        token_hex.assert_called_once_with(32)
        args, kwargs = run.call_args
        self.assertEqual(args[0], transport._ssh_arguments())
        request = json.loads(kwargs["input"].decode("utf-8"))
        self.assertEqual(request, {
            "action": "inspect",
            "operation_id": OPERATION_ID,
            "request_digest": DIGEST,
            "claim_id": CLAIM_ID,
            "nonce": "b" * 64,
        })
        self.assertIs(kwargs["shell"], False)
        self.assertIs(kwargs["check"], False)
        self.assertIs(kwargs["close_fds"], True)
        self.assertEqual(kwargs["timeout"], transport.SSH_TIMEOUT_SECONDS)
        verify.assert_called_once_with(
            b'{"signed":"evidence"}',
            operation_id=OPERATION_ID,
            request_digest=DIGEST,
            claim_id=CLAIM_ID,
            nonce="b" * 64,
        )

    @patch("app.services.firewall_claim_transport.verify_inspect_json")
    @patch("app.services.firewall_claim_transport.subprocess.run")
    def test_timeout_is_rejected_without_retry_or_verification(self, run, verify):
        run.side_effect = subprocess.TimeoutExpired("ssh", transport.SSH_TIMEOUT_SECONDS)
        with self.assertRaises(transport.FirewallClaimTransportError):
            transport.inspect_claim_record(valid_record())
        run.assert_called_once()
        verify.assert_not_called()

    @patch("app.services.firewall_claim_transport.verify_inspect_json")
    @patch("app.services.firewall_claim_transport.subprocess.run")
    def test_nonzero_exit_is_rejected_without_verification(self, run, verify):
        run.return_value = MagicMock(returncode=1, stdout=b"", stderr=b"failed")
        with self.assertRaises(transport.FirewallClaimTransportError):
            transport.inspect_claim_record(valid_record())
        run.assert_called_once()
        verify.assert_not_called()

    @patch("app.services.firewall_claim_transport.verify_inspect_json")
    @patch("app.services.firewall_claim_transport.subprocess.run")
    def test_os_error_is_rejected_without_verification(self, run, verify):
        run.side_effect = OSError("unavailable")
        with self.assertRaises(transport.FirewallClaimTransportError):
            transport.inspect_claim_record(valid_record())
        run.assert_called_once()
        verify.assert_not_called()

    @patch("app.services.firewall_claim_transport.verify_inspect_json")
    @patch("app.services.firewall_claim_transport.subprocess.run")
    def test_invalid_record_never_starts_ssh(self, run, verify):
        with self.assertRaises(transport.FirewallClaimTransportError):
            transport.inspect_claim_record(valid_record(request_digest="invalid"))
        run.assert_not_called()
        verify.assert_not_called()

    @patch("app.services.firewall_claim_transport.verify_inspect_json")
    @patch("app.services.firewall_claim_transport.subprocess.run")
    def test_invalid_evidence_is_rejected(self, run, verify):
        run.return_value = MagicMock(returncode=0, stdout=b"invalid evidence", stderr=b"")
        verify.side_effect = transport.FirewallInspectEvidenceError("invalid_signature")
        with self.assertRaises(transport.FirewallClaimTransportError):
            transport.inspect_claim_record(valid_record())
        run.assert_called_once()
        verify.assert_called_once()


class TestSendPendingClaims(unittest.TestCase):
'''
if s.count(anchor) != 1:
    raise SystemExit("ABORT: expected insertion point mismatch")
p.write_text(s.replace(anchor, addition, 1))
print("Inspect Transport tests added")
PY
