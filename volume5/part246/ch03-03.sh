# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 246 — Chapter 3: Rechecking State When Reading
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
import os
import tempfile
from pathlib import Path

path = Path("tests/test_firewall_inspect_evidence_store.py")
source = path.read_text(encoding="utf-8")

marker = '\n\nif __name__ == "__main__":\n'
addition = '''

    def test_rejects_evidence_after_claim_enters_recovery_required(self):
        self.conn.execute("BEGIN IMMEDIATE")
        self.save()
        self.conn.commit()

        self.conn.execute(
            "UPDATE firewall_claim_outbox SET status = 'recovery_required' "
            "WHERE operation_id = ?",
            (self.OPERATION_ID,),
        )
        self.conn.commit()

        with self.assertRaises(store.FirewallInspectEvidenceStoreError):
            store.verify_stored_evidence(
                self.conn,
                operation_id=self.OPERATION_ID,
                request_digest=self.DIGEST,
                claim_id=self.CLAIM_ID,
                now=self.NOW + 2,
            )

    def test_rejects_evidence_after_authorization_expires(self):
        self.conn.execute("BEGIN IMMEDIATE")
        self.save()
        self.conn.commit()

        self.conn.execute(
            "UPDATE firewall_authorization_outbox SET status = 'expired' "
            "WHERE operation_id = ?",
            (self.OPERATION_ID,),
        )
        self.conn.commit()

        with self.assertRaises(store.FirewallInspectEvidenceStoreError):
            store.verify_stored_evidence(
                self.conn,
                operation_id=self.OPERATION_ID,
                request_digest=self.DIGEST,
                claim_id=self.CLAIM_ID,
                now=self.NOW + 2,
            )
'''

count = source.count(marker)
if count != 1:
    raise SystemExit(f"PATCH_ABORT: expected one insertion point, found {count}")
if "test_rejects_evidence_after_claim_enters_recovery_required" in source:
    raise SystemExit("PATCH_ABORT: test already exists")

updated = source.replace(marker, addition + marker, 1)
ast.parse(updated, filename=str(path))
compile(updated, str(path), "exec")

fd, temporary = tempfile.mkstemp(
    prefix=path.name + ".",
    suffix=".tmp",
    dir=str(path.parent),
)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(updated)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temporary, path)
except BaseException:
    try:
        os.unlink(temporary)
    except FileNotFoundError:
        pass
    raise

print("TESTS_ADDED", 2)
print("AST_PARSE_PASS")
print("COMPILE_PASS")
PY
