# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 254 — Chapter 2: Tests
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
import tempfile
from pathlib import Path

path = Path("tests/test_firewall_claim_gate_e2e.py")
source = path.read_text()

old = "                    auth_result = auth_transport.send_pending_authorizations()\n"
new = """                    auth_result = auth_transport.send_pending_authorizations(
                        ssh_config=auth_transport.TEST_SSH_CONFIG,
                        verifier_config=auth_transport.TEST_VERIFIER_CONFIG,
                    )
"""
assert source.count(old) == 1, source.count(old)
updated = source.replace(old, new, 1)
ast.parse(updated)

backup = path.with_name(path.name + ".bak-explicit-auth-test-config")
assert not backup.exists(), f"backup already exists: {backup}"
backup.write_text(source)
print("BACKUP_CREATED", backup)

with tempfile.NamedTemporaryFile(
    mode="w", encoding="utf-8", dir=path.parent, delete=False
) as handle:
    handle.write(updated)
    temporary = Path(handle.name)

temporary.replace(path)
print("EXPLICIT_TEST_SSH_CONFIG_ADDED")
print("EXPLICIT_TEST_VERIFIER_CONFIG_ADDED")
print("AST_PARSE_PASS")
PY
