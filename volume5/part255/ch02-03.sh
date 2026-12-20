# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 255 — Chapter 2: The Worker and inspect Paths
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import shutil

path = Path("tests/test_firewall_claim_transport.py")
source = path.read_text()
backup = path.with_name(path.name + ".bak-explicit-inspect-ssh-config")
shutil.copy2(path, backup)

anchor = '''    @patch("app.services.firewall_claim_transport.verify_inspect_json")
    @patch("app.services.firewall_claim_transport.subprocess.run")
    def test_timeout_is_rejected_without_retry_or_verification(self, run, verify):
'''
addition = '''    @patch("app.services.firewall_claim_transport.verify_inspect_json")
    @patch("app.services.firewall_claim_transport.subprocess.run")
    def test_explicit_ssh_config_controls_arguments_and_timeout(self, run, verify):
        run.return_value = MagicMock(
            returncode=0,
            stdout=b'{"signed":"evidence"}',
            stderr=b"",
        )
        verify.return_value = {"operation_id": OPERATION_ID}
        config = transport.SSHTransportConfig(
            binary="/test-only/ssh",
            private_key="/test-only/client_ed25519",
            known_hosts="/test-only/known_hosts",
            destination="test-user@192.0.2.10",
            timeout_seconds=7,
        )

        transport.inspect_claim_record(
            valid_record(),
            ssh_config=config,
        )

        args, kwargs = run.call_args
        self.assertEqual(args[0], [
            "/test-only/ssh",
            "-T",
            "-i", "/test-only/client_ed25519",
            "-o", "BatchMode=yes",
            "-o", "IdentitiesOnly=yes",
            "-o", "StrictHostKeyChecking=yes",
            "-o", "UserKnownHostsFile=/test-only/known_hosts",
            "-o", "ConnectTimeout=5",
            "-o", "ClearAllForwardings=yes",
            "test-user@192.0.2.10",
        ])
        self.assertEqual(kwargs["timeout"], 7)
        self.assertIs(kwargs["shell"], False)
        self.assertIs(kwargs["check"], False)
        self.assertIs(kwargs["close_fds"], True)
        verify.assert_called_once()
        self.assertIsNone(verify.call_args.kwargs["verifier_config"])

'''
assert source.count(anchor) == 1
source = source.replace(anchor, addition + anchor, 1)

ast.parse(source)
temp = path.with_suffix(".py.tmp")
temp.write_text(source)
temp.replace(path)
print(f"BACKUP_CREATED {backup}")
print("EXPLICIT_INSPECT_SSH_ARGUMENT_TEST_ADDED")
print("AST_PARSE_PASS")
PY
