# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 246 — Chapter 4: Including It in DB Initialization
# Run on: VM 230
# Script 3 of chapter 4 in this part

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
import os
import tempfile
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
source = path.read_text(encoding="utf-8")

old = '''                self.assertEqual(
                    conn.execute("PRAGMA integrity_check").fetchone()[0],
                    "ok",
                )
            finally:
                conn.close()

    def test_database_initialization_adds_audit_reason_preserving_legacy_rows(self):
'''

new = '''                self.assertEqual(
                    conn.execute("PRAGMA integrity_check").fetchone()[0],
                    "ok",
                )

                evidence_objects = {
                    row[0]
                    for row in conn.execute(
                        """
                        SELECT name FROM sqlite_master
                        WHERE name IN (
                            'firewall_inspect_evidence',
                            'idx_firewall_inspect_evidence_claim',
                            'firewall_inspect_evidence_no_update',
                            'firewall_inspect_evidence_no_delete'
                        )
                        """
                    ).fetchall()
                }
                self.assertEqual(
                    evidence_objects,
                    {
                        "firewall_inspect_evidence",
                        "idx_firewall_inspect_evidence_claim",
                        "firewall_inspect_evidence_no_update",
                        "firewall_inspect_evidence_no_delete",
                    },
                )

                evidence_columns = {
                    row[1]
                    for row in conn.execute(
                        'PRAGMA table_info("firewall_inspect_evidence")'
                    ).fetchall()
                }
                self.assertTrue({
                    "evidence_id",
                    "operation_id",
                    "request_digest",
                    "claim_id",
                    "nonce",
                    "key_id",
                    "issued_at",
                    "raw_response",
                    "raw_sha256",
                    "verified_payload_json",
                    "verified_at",
                }.issubset(evidence_columns))
            finally:
                conn.close()

    def test_database_initialization_adds_audit_reason_preserving_legacy_rows(self):
'''

if source.count(old) != 1:
    raise SystemExit(
        f"PATCH_ABORT: expected one target, found {source.count(old)}"
    )

updated = source.replace(old, new, 1)
ast.parse(updated, filename=str(path))
compile(updated, str(path), "exec")

backup = path.with_name(path.name + ".bak-inspect-evidence-schema-test")
if backup.exists():
    raise SystemExit(f"PATCH_ABORT: backup already exists: {backup}")

import shutil
shutil.copy2(path, backup)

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

print("PATCH_APPLIED")
print("BACKUP", backup)
print("AST_PARSE_PASS")
print("COMPILE_PASS")
PY
