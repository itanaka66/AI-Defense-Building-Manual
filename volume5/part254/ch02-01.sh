# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 254 — Chapter 2: Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("tests/test_firewall_authorization_transport.py")
source = path.read_text()

def replace(old, new, count, label):
    global source
    actual = source.count(old)
    if actual != count:
        raise SystemExit(f"{label}: expected {count}, found {actual}; no file written")
    source = source.replace(old, new)

def replace_in_method(class_name, method_name, old, new):
    global source
    class_start = source.index(f"class {class_name}(")
    method_start = source.index(f"    def {method_name}(", class_start)
    next_method = source.find("\n    def ", method_start + 1)
    next_class = source.find("\nclass ", method_start + 1)
    ends = [p for p in (next_method, next_class) if p != -1]
    method_end = min(ends) if ends else len(source)
    section = source[method_start:method_end]
    if section.count(old) != 1:
        raise SystemExit(f"{method_name}: expected one target, found {section.count(old)}; no file written")
    section = section.replace(old, new, 1)
    source = source[:method_start] + section + source[method_end:]

replace(
    "os.chmod(_TEST_PUBLIC_KEY_PATH, 0o644)\ntransport.settings.firewall_authorization_public_key_file = _TEST_PUBLIC_KEY_PATH\n",
    "os.chmod(_TEST_PUBLIC_KEY_PATH, 0o644)\n_TEST_VERIFIER_CONFIG = transport.AuthorizationVerifierConfig(\n    public_key_path=_TEST_PUBLIC_KEY_PATH,\n    owner_uid=os.getuid(),\n)\n_TEST_SSH_CONFIG = transport.TEST_SSH_CONFIG\n",
    1, "global settings mutation",
)
replace(
    "                        expected_jti=JTI,\n                    )\n",
    "                        expected_jti=JTI,\n                        verifier_config=_TEST_VERIFIER_CONFIG,\n                    )\n",
    1, "invalid signature verifier config",
)
replace(
    "            expected_jti=JTI,\n        )\n\n    def test_accepts_valid_ed25519_signature(self):\n",
    "            expected_jti=JTI,\n            verifier_config=_TEST_VERIFIER_CONFIG,\n        )\n\n    def test_accepts_valid_ed25519_signature(self):\n",
    1, "signature helper verifier config",
)
replace(
    "        with patch.object(\n            transport.settings,\n            \"firewall_authorization_public_key_file\",\n            other_path,\n        ):\n            with self.assertRaises(transport.FirewallAuthorizationTransportError):\n                self.verify(TOKEN)\n",
    "        other_config = transport.AuthorizationVerifierConfig(\n            public_key_path=other_path,\n            owner_uid=os.getuid(),\n        )\n        with self.assertRaises(transport.FirewallAuthorizationTransportError):\n            transport._verify_token_record(\n                TOKEN, operation_id=OPERATION_ID, request_digest=DIGEST,\n                expected_jti=JTI, verifier_config=other_config,\n            )\n",
    1, "different public key config",
)
replace(
    "    def test_rejects_signature_from_different_public_key(self):\n",
    "    def test_explicit_verifier_config_ignores_global_key_path(self):\n        with patch.object(\n            transport.settings,\n            \"firewall_authorization_public_key_file\",\n            \"/nonexistent/production-key.pub\",\n        ):\n            self.assertEqual(self.verify(TOKEN), PAYLOAD)\n\n    def test_rejects_signature_from_different_public_key(self):\n",
    1, "verifier isolation test",
)
replace_in_method(
    "TestFirewallAuthorizationSSHTransport",
    "test_sends_exact_stored_token_without_shell",
    "        result = transport._send_record(self.record)\n",
    "        result = transport._send_record(\n            self.record, ssh_config=_TEST_SSH_CONFIG,\n            verifier_config=_TEST_VERIFIER_CONFIG,\n        )\n",
)
replace(
    "        self.assertEqual(args[0], transport._ssh_arguments())\n",
    "        self.assertEqual(args[0], transport._ssh_arguments(_TEST_SSH_CONFIG))\n",
    2, "send and lookup SSH arguments",
)
replace(
    '        self.assertEqual(kwargs["timeout"], transport.SSH_TIMEOUT_SECONDS)\n',
    '        self.assertEqual(kwargs["timeout"], _TEST_SSH_CONFIG.timeout_seconds)\n',
    1, "send timeout",
)
replace_in_method(
    "TestFirewallAuthorizationSSHTransport",
    "test_invalid_unicode_token_is_rejected_before_ssh",
    "            transport._send_record(record)\n",
    "            transport._send_record(\n                record, ssh_config=_TEST_SSH_CONFIG,\n                verifier_config=_TEST_VERIFIER_CONFIG,\n            )\n",
)
for method in (
    "test_nonzero_exit_is_rejected",
    "test_timeout_is_rejected",
    "test_os_error_is_rejected",
):
    replace_in_method(
        "TestFirewallAuthorizationSSHTransport", method,
        "            transport._send_record(self.record)\n",
        "            transport._send_record(\n                self.record, ssh_config=_TEST_SSH_CONFIG,\n                verifier_config=_TEST_VERIFIER_CONFIG,\n            )\n",
    )

replace_in_method(
    "TestFirewallAuthorizationLookupSSHTransport",
    "test_sends_read_only_lookup_request",
    "        result = transport._lookup_record(self.record)\n",
    "        result = transport._lookup_record(\n            self.record, ssh_config=_TEST_SSH_CONFIG,\n            verifier_config=_TEST_VERIFIER_CONFIG,\n        )\n",
)
for method in (
    "test_rejects_remote_jti_mismatch",
    "test_rejects_nonzero_exit",
    "test_rejects_timeout",
):
    replace_in_method(
        "TestFirewallAuthorizationLookupSSHTransport", method,
        "            transport._lookup_record(self.record)\n",
        "            transport._lookup_record(\n                self.record, ssh_config=_TEST_SSH_CONFIG,\n                verifier_config=_TEST_VERIFIER_CONFIG,\n            )\n",
    )

ast.parse(source)
backup = path.with_name(path.name + ".bak-explicit-auth-transport-test-config")
if backup.exists():
    raise SystemExit(f"Backup already exists: {backup}; no file written")
shutil.copy2(path, backup)
fd, temporary = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
try:
    with os.fdopen(fd, "w") as handle:
        handle.write(source)
        handle.flush()
        os.fsync(handle.fileno())
    os.chmod(temporary, path.stat().st_mode)
    os.replace(temporary, path)
except Exception:
    try:
        os.unlink(temporary)
    except FileNotFoundError:
        pass
    raise

print(f"BACKUP_CREATED {backup}")
print("GLOBAL_AUTHORIZATION_KEY_MUTATION_REMOVED")
print("EXPLICIT_TEST_VERIFIER_CONFIG_ADDED")
print("EXPLICIT_TEST_SSH_CONFIG_ADDED")
print("PRE_SSH_LOOKUP_REJECTION_TESTS_UNCHANGED")
print("AST_PARSE_PASS")
PY
