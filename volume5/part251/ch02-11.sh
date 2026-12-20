# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 251 — Chapter 2: Separating the Authorization DB
# Run on: VM 230
# Script 11 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
import shutil
from pathlib import Path

path = Path("tests/test_firewall_authorization_transport_integration.py")
source = path.read_text()
target = "    def test_success_registers_outbox_record(self, run, connection):\n"
replacement = (
    "    @patch.object(transport, \"_connection\")\n"
    "    @patch.object(transport.subprocess, \"run\")\n"
    + target
)
assert source.count(target) == 1, "target occurrence mismatch"
assert replacement not in source, "decorators already present"
backup = path.with_name(path.name + ".bak-restore-success-decorators")
shutil.copy2(path, backup)
updated = source.replace(target, replacement, 1)
ast.parse(updated)
path.write_text(updated)
print("BACKUP_CREATED", backup.name)
print("SUCCESS_TEST_DECORATORS_RESTORED")
print("AST_PARSE_PASS")
PY
