# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 255 — Chapter 1: Authorization Lookup
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
import os
import shutil
import tempfile
from pathlib import Path

path = Path("tests/test_firewall_authorization_transport_integration.py")
source = path.read_text()
start = source.index("    def test_reconcile_explicit_db_path_never_uses_default_database_connection(self):")
end = source.find("\n    def ", start + 1)
if end < 0:
    end = len(source)
section = source[start:end]

old = "        lookup.assert_called_once()\n"
new = (
    "        lookup.assert_called_once()\n"
    "        self.assertEqual(lookup.call_args.kwargs, {\n"
    "            \"ssh_config\": self._ssh_config,\n"
    "            \"verifier_config\": self._verifier_config,\n"
    "        })\n"
)
if section.count(old) != 1:
    raise SystemExit(f"EXPECTED_ONE_LOOKUP_ASSERTION_FOUND_{section.count(old)}")

updated = source[:start] + section.replace(old, new, 1) + source[end:]
ast.parse(updated)

backup = path.with_name(path.name + ".bak-lookup-config-propagation")
if backup.exists():
    raise SystemExit(f"BACKUP_ALREADY_EXISTS: {backup}")
shutil.copy2(path, backup)

fd, temporary = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
try:
    with os.fdopen(fd, "w") as stream:
        stream.write(updated)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temporary, path)
except BaseException:
    if os.path.exists(temporary):
        os.unlink(temporary)
    raise

print(f"BACKUP_CREATED {backup}")
print("LOOKUP_CONFIG_PROPAGATION_ASSERTION_ADDED")
print("AST_PARSE_PASS")
PY
