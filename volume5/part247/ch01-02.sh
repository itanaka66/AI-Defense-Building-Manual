# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 247 — Chapter 1: Adding the Evidence Check
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && /usr/bin/python3 - <<'PY'
import ast
import os
import shutil
import tempfile
from pathlib import Path

path = Path("tests/test_firewall_execution_claim_gate.py")
source = path.read_text(encoding="utf-8")

old_import = (
    "from app.services import firewall_claim_outbox as claim_outbox\n"
)
new_import = (
    old_import
    + "from app.services import firewall_inspect_evidence_store as inspect_store\n"
)
if source.count(old_import) != 1:
    raise SystemExit("PATCH_ABORT: import anchor count mismatch")
updated = source.replace(old_import, new_import)

old_schema = (
    "        auth_outbox.initialize_schema(conn)\n"
    "        claim_outbox.initialize_schema(conn)\n"
)
new_schema = (
    "        auth_outbox.initialize_schema(conn)\n"
    "        claim_outbox.initialize_schema(conn)\n"
    "        inspect_store.initialize_schema(conn)\n"
)
if updated.count(old_schema) != 1:
    raise SystemExit("PATCH_ABORT: schema anchor count mismatch")
updated = updated.replace(old_schema, new_schema)

old_test = '''    def test_valid_claim_starts_execution(self):
        self._mark_valid_claim()
        result = self._start()
        self.assertEqual(result["status"], "executing")
'''
new_test = '''    def test_valid_claim_without_inspect_evidence_is_rejected(self):
        self._mark_valid_claim()
        with self.assertRaises(ExecutionIntegrityError):
            self._start()
        self._assert_still_claimed()
'''
if updated.count(old_test) != 1:
    raise SystemExit("PATCH_ABORT: positive test anchor count mismatch")
updated = updated.replace(old_test, new_test)

ast.parse(updated)
backup = path.with_name(path.name + ".bak-inspect-evidence-fixture")
if backup.exists():
    raise SystemExit("PATCH_ABORT: backup already exists")
shutil.copy2(path, backup)

fd, temp_name = tempfile.mkstemp(
    prefix=".firewall_execution_claim_gate.",
    suffix=".tmp",
    dir=str(path.parent),
)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(updated)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temp_name, path)
except Exception:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise

print("BACKUP_CREATED", backup)
print("AST_PARSE_PASS")
print("EVIDENCE_SCHEMA_FIXTURE_ADDED")
print("MISSING_EVIDENCE_REJECTION_TEST_ADDED")
PY
