# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 3: Tests
# Section: 3.1 Authorization ID and lookup over SSH
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

p = Path("tests/test_firewall_authorization_transport.py")
s = p.read_text()
assert "class TestFirewallAuthorizationLookupSSHTransport" not in s

anchor = "\n\nif __name__ == \"__main__\":\n"
assert s.count(anchor) == 1

block = '''

class TestFirewallAuthorizationTokenJTI(unittest.TestCase):
    def token(self, jti):
        return json.dumps(
            {"payload": {"jti": jti}, "signature": "test-signature"},
            separators=(",", ":"),
        )

    def test_reads_valid_jti(self):
        jti = "a" * 64
        self.assertEqual(transport._token_jti(self.token(jti)), jti)

    def test_rejects_invalid_jti(self):
        for jti in ("", "test-jti", "A" * 64, "a" * 63, None, 123):
            with self.subTest(jti=jti):
                with self.assertRaises(transport.FirewallAuthorizationTransportError):
                    transport._token_jti(self.token(jti))


class TestFirewallAuthorizationLookupSSHTransport(unittest.TestCase):
    def setUp(self):
        self.jti = "a" * 64
        self.record = {
            "operation_id": OPERATION_ID,
            "request_digest": DIGEST,
            "jti": self.jti,
            "token": json.dumps(
                {
                    "payload": {"jti": self.jti},
                    "signature": "test-signature",
                },
                separators=(",", ":"),
            ),
        }

    def response(self, **overrides):
        value = {
            "ok": True,
            "action": "lookup",
            "operation_id": OPERATION_ID,
            "status": "authorized",
            "expires_at": 1797033900,
            "request_digest": DIGEST,
            "authorization_jti": self.jti,
            "mutated": False,
        }
        value.update(overrides)
        return json.dumps(value, separators=(",", ":")).encode()

    @patch.object(transport.subprocess, "run")
    def test_sends_read_only_lookup_request(self, run):
        run.return_value = subprocess.CompletedProcess(
            args=[], returncode=0, stdout=self.response(), stderr=b""
        )
        result = transport._lookup_record(self.record)
        self.assertEqual(json.loads(result)["authorization_jti"], self.jti)
        args, kwargs = run.call_args
        self.assertEqual(args[0], transport._ssh_arguments())
        self.assertFalse(kwargs["shell"])
        self.assertEqual(
            json.loads(kwargs["input"]),
            {
                "action": "lookup",
                "operation_id": OPERATION_ID,
                "request_digest": DIGEST,
            },
        )

    @patch.object(transport.subprocess, "run")
    def test_rejects_token_and_outbox_jti_mismatch_without_ssh(self, run):
        self.record["jti"] = "b" * 64
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            transport._lookup_record(self.record)
        run.assert_not_called()

    @patch.object(transport.subprocess, "run")
    def test_rejects_remote_jti_mismatch(self, run):
        run.return_value = subprocess.CompletedProcess(
            args=[], returncode=0,
            stdout=self.response(authorization_jti="b" * 64),
            stderr=b"",
        )
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            transport._lookup_record(self.record)

    @patch.object(transport.subprocess, "run")
    def test_rejects_nonzero_exit(self, run):
        run.return_value = subprocess.CompletedProcess(
            args=[], returncode=2, stdout=b"", stderr=b"failed"
        )
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            transport._lookup_record(self.record)

    @patch.object(transport.subprocess, "run")
    def test_rejects_timeout(self, run):
        run.side_effect = subprocess.TimeoutExpired(
            cmd=transport.SSH_BINARY, timeout=transport.SSH_TIMEOUT_SECONDS
        )
        with self.assertRaises(transport.FirewallAuthorizationTransportError):
            transport._lookup_record(self.record)
'''

s = s.replace(anchor, block + anchor, 1)
compile(s, str(p), "exec")
p.write_text(s)
print("UPDATED: token JTI and lookup SSH tests added")
PY
