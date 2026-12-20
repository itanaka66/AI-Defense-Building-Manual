# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 3: Migrating the Verification Records Table from Its Old Form
# Section: 3.2 The Fix
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add a test for migrating the old verification schema
# Changes: only the shadow test file. No effect on production

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path(
    "/var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_service.py"
)
source = path.read_text()

anchor = '\n\nif __name__ == "__main__":\n    unittest.main()\n'

test = '''

    def test_legacy_schema_migration_preserves_records_and_adds_guard(self):
        conn = sqlite3.connect(":memory:")
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA foreign_keys = ON")

        try:
            conn.executescript("""
                CREATE TABLE execution_records (
                    execution_id TEXT PRIMARY KEY
                );

                INSERT INTO execution_records (execution_id)
                VALUES ('legacy-execution');

                CREATE TABLE execution_verifications (
                    verification_id TEXT PRIMARY KEY,
                    execution_id TEXT NOT NULL,
                    verifier_id TEXT NOT NULL,
                    result TEXT NOT NULL,
                    evidence_type TEXT NOT NULL,
                    evidence_ref TEXT,
                    evidence_sha256 TEXT,
                    reason TEXT NOT NULL,
                    verified_at TEXT NOT NULL,
                    FOREIGN KEY (execution_id)
                        REFERENCES execution_records(execution_id)
                );

                INSERT INTO execution_verifications (
                    verification_id,
                    execution_id,
                    verifier_id,
                    result,
                    evidence_type,
                    evidence_ref,
                    reason,
                    verified_at
                ) VALUES (
                    'legacy-verification',
                    'legacy-execution',
                    'legacy-verifier',
                    'verified',
                    'manual',
                    'legacy-evidence',
                    'Legacy record',
                    '2026-01-01T00:00:00Z'
                );
            """)
            conn.commit()

            initialize_execution_verification_schema(conn)

            columns = {
                row["name"]
                for row in conn.execute(
                    "PRAGMA table_info(execution_verifications)"
                ).fetchall()
            }
            self.assertIn("verifier_principal_id", columns)

            legacy = conn.execute(
                """
                SELECT verification_id, verifier_id, verifier_principal_id
                FROM execution_verifications
                WHERE verification_id = ?
                """,
                ("legacy-verification",),
            ).fetchone()

            self.assertIsNotNone(legacy)
            self.assertEqual(legacy["verifier_id"], "legacy-verifier")
            self.assertIsNone(legacy["verifier_principal_id"])

            with self.assertRaises(sqlite3.IntegrityError):
                conn.execute(
                    """
                    INSERT INTO execution_verifications (
                        verification_id,
                        execution_id,
                        verifier_id,
                        result,
                        evidence_type,
                        evidence_ref,
                        reason,
                        verified_at
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                    """,
                    (
                        "missing-principal",
                        "legacy-execution",
                        "new-verifier",
                        "verified",
                        "manual",
                        "new-evidence",
                        "Missing principal",
                        "2026-01-02T00:00:00Z",
                    ),
                )

            conn.execute(
                """
                INSERT INTO execution_verifications (
                    verification_id,
                    execution_id,
                    verifier_id,
                    verifier_principal_id,
                    result,
                    evidence_type,
                    evidence_ref,
                    reason,
                    verified_at
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    "new-verification",
                    "legacy-execution",
                    "new-verifier",
                    "new-principal",
                    "verified",
                    "manual",
                    "new-evidence",
                    "New record",
                    "2026-01-02T00:00:00Z",
                ),
            )
            conn.commit()
        finally:
            conn.close()
'''

if source.count(anchor) != 1:
    raise SystemExit("ABORT: expected test-file insertion point not found exactly once")

updated = source.replace(anchor, test + anchor, 1)
compile(updated, str(path), "exec")
path.write_text(updated)

print("Added legacy schema migration test")
print("Python syntax: OK")
PY
