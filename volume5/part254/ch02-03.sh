# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 254 — Chapter 2: Tests
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
import os
import tempfile
from pathlib import Path

path = Path("tests/test_firewall_authorization_transport_integration.py")
original = path.read_text()
source = original

assert "import os\n" not in source
assert source.count("import json\n") == 1
source = source.replace("import json\n", "import json\nimport os\n", 1)

send_old = "transport.send_pending_authorizations("
reconcile_old = "transport.reconcile_unknown_authorizations("
assert source.count(send_old) == 11, source.count(send_old)
assert source.count(reconcile_old) == 4, source.count(reconcile_old)

source = source.replace(send_old, "self._send_pending_authorizations(")
source = source.replace(reconcile_old, "self._reconcile_unknown_authorizations(")

old_setup = "        cls._original_public_key_path = transport.settings.firewall_authorization_public_key_file\n"
old_assignment = "        transport.settings.firewall_authorization_public_key_file = str(cls._public_key_path)\n"
old_teardown = "        transport.settings.firewall_authorization_public_key_file = cls._original_public_key_path\n"
assert source.count(old_setup) == 1
assert source.count(old_assignment) == 1
assert source.count(old_teardown) == 1

source = source.replace(old_setup, "", 1)
source = source.replace(old_assignment, '''        cls._verifier_config = transport.AuthorizationVerifierConfig(
            public_key_path=str(cls._public_key_path),
            owner_uid=os.getuid(),
        )
        cls._ssh_config = transport.TEST_SSH_CONFIG
''', 1)
source = source.replace(old_teardown, "", 1)

marker = "    def setUp(self):\n"
helpers = '''    def _send_pending_authorizations(self, **kwargs):
        return transport.send_pending_authorizations(
            ssh_config=self._ssh_config,
            verifier_config=self._verifier_config,
            **kwargs,
        )

    def _reconcile_unknown_authorizations(self, **kwargs):
        return transport.reconcile_unknown_authorizations(
            ssh_config=self._ssh_config,
            verifier_config=self._verifier_config,
            **kwargs,
        )

'''
assert source.count(marker) == 1
source = source.replace(marker, helpers + marker, 1)

assert source.count("self._send_pending_authorizations(") == 11
assert source.count("self._reconcile_unknown_authorizations(") == 4
assert source.count("transport.send_pending_authorizations(") == 1
assert source.count("transport.reconcile_unknown_authorizations(") == 1
assert "transport.settings.firewall_authorization_public_key_file =" not in source

ast.parse(source)
backup = path.with_name(path.name + ".bak-explicit-auth-transport-test-config")
assert not backup.exists(), f"backup already exists: {backup}"
backup.write_text(original)
print("BACKUP_CREATED", backup)

with tempfile.NamedTemporaryFile(
    mode="w", encoding="utf-8", dir=path.parent, delete=False
) as handle:
    handle.write(source)
    temporary = Path(handle.name)

temporary.replace(path)
print("GLOBAL_AUTHORIZATION_KEY_MUTATION_REMOVED")
print("EXPLICIT_TEST_VERIFIER_CONFIG_ADDED")
print("EXPLICIT_TEST_SSH_CONFIG_ADDED")
print("SEND_WORKER_CALLS_REPLACED", 11)
print("RECONCILE_WORKER_CALLS_REPLACED", 4)
print("AST_PARSE_PASS")
PY
