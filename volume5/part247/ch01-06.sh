# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 247 — Chapter 1: Adding the Evidence Check
# Section: 1.1 Evidence with the Set Absent
# Run on: VM 230
# Script 6 of chapter 1 in this part

cd /opt/ai-defense-manager && /usr/bin/python3 - <<'PY'
import ast
import os
import shutil
import tempfile
from pathlib import Path

path = Path("tests/test_firewall_execution_claim_gate.py")
source = path.read_text(encoding="utf-8")

old = "    def _save_actionable_inspect_evidence(self):\n"
new = "    def _save_actionable_inspect_evidence(self, firewall_state=\"set_present\"):\n"
if source.count(old) != 1:
    raise SystemExit("PATCH_ABORT: helper signature count mismatch")
updated = source.replace(old, new)

anchor = '''        canonical = json.dumps(
            payload,
'''
replacement = '''        if firewall_state == "set_absent":
            payload["firewall_state"] = "set_absent"
            payload["candidate_drop_rule"] = None
            payload.pop("remaining_seconds")
            payload["snapshot"].update({
                "installed": False,
                "set_present": False,
                "rule_present": False,
                "remaining_seconds": None,
            })
        elif firewall_state != "set_present":
            raise ValueError("Unsupported test firewall state")

        canonical = json.dumps(
            payload,
'''
if updated.count(anchor) != 1:
    raise SystemExit("PATCH_ABORT: canonical payload anchor count mismatch")
updated = updated.replace(anchor, replacement)

test_anchor = '''    def test_valid_signed_inspect_evidence_starts_execution(self):
        self._mark_valid_claim()
        self._save_actionable_inspect_evidence()
        result = self._start()
        self.assertEqual(result["status"], "executing")

'''
new_test = test_anchor + '''    def test_signed_set_absent_inspect_evidence_is_rejected(self):
        self._mark_valid_claim()
        self._save_actionable_inspect_evidence("set_absent")
        with self.assertRaises(ExecutionIntegrityError):
            self._start()
        self._assert_still_claimed()

'''
if updated.count(test_anchor) != 1:
    raise SystemExit("PATCH_ABORT: positive test anchor count mismatch")
updated = updated.replace(test_anchor, new_test)

ast.parse(updated)
backup = path.with_name(path.name + ".bak-inspect-evidence-absent-test")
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
print("SET_ABSENT_SIGNED_FIXTURE_ADDED")
print("NON_ACTIONABLE_EVIDENCE_REJECTION_TEST_ADDED")
PY
