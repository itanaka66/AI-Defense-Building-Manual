# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 250 — Chapter 3: Remaining Claims Unchanged
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
import ast
import shutil
from pathlib import Path

path = Path("tests/test_firewall_inspect_worker.py")
source = path.read_text(encoding="utf-8")

old = '''        self.assertEqual(result["expired"], 0)
        self.assertEqual(result["attempted"], 1)
        self.assertEqual(result["succeeded"], 1)
        inspect_mock.assert_called_once()
'''
new = '''        self.assertEqual(result["selected"], 1)
        self.assertEqual(result["expired"], 0)
        self.assertEqual(result["attempted"], 1)
        self.assertEqual(result["succeeded"], 1)
        with self._connection() as conn:
            deferred = conn.execute(
                "SELECT claimed_at, lease_expires_at FROM firewall_claim_outbox "
                "WHERE operation_id = ?",
                (OPERATION_ID,),
            ).fetchone()
            deferred_attempt = conn.execute(
                "SELECT 1 FROM firewall_inspect_attempts WHERE operation_id = ?",
                (OPERATION_ID,),
            ).fetchone()
            deferred_evidence = conn.execute(
                "SELECT 1 FROM firewall_inspect_evidence WHERE operation_id = ?",
                (OPERATION_ID,),
            ).fetchone()
        self.assertEqual(deferred["lease_expires_at"], self.now - 1)
        self.assertIsNone(deferred_attempt)
        self.assertIsNone(deferred_evidence)
        inspect_mock.assert_called_once()
'''
assert source.count(old) == 1, "expired test assertion block mismatch"
updated = source.replace(old, new)
ast.parse(updated)

backup = path.with_name(path.name + ".bak-deferred-claim-check")
assert not backup.exists(), f"backup already exists: {backup}"
shutil.copy2(path, backup)

tmp = path.with_name(path.name + ".tmp")
tmp.write_text(updated, encoding="utf-8")
ast.parse(tmp.read_text(encoding="utf-8"))
tmp.replace(path)

print("BACKUP_CREATED", backup.name)
print("DEFERRED_CLAIM_ASSERTIONS_ADDED")
print("AST_PARSE_PASS")
PY
