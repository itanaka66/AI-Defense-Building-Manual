# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 2: Adding executor_principal_id
# Section: 2.1 The Migration
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow execution_gateway.py and migration tests
# Purpose: add an additive migration for executor_principal_id and regression tests
# Changes: 2 shadow source files only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

source = Path("app/services/execution_gateway.py")
text = source.read_text()

old = '''    sql = (table[0] or "").lower()
    required = (
        "'cancel_requested'", "'cancelled'",
        "'timed_out'", "'recovery_required'",
    )
    if all(value in sql for value in required):
        return
'''

new = '''    sql = (table[0] or "").lower()
    columns_present = {
        row[1]
        for row in conn.execute(
            "PRAGMA table_info(execution_records)"
        ).fetchall()
    }

    # Additive migration: legacy executor_id remains unchanged.
    # Existing rows retain NULL because their executor identity is unbound.
    if "executor_principal_id" not in columns_present:
        conn.execute(
            "ALTER TABLE execution_records "
            "ADD COLUMN executor_principal_id TEXT"
        )

    required = (
        "'cancel_requested'", "'cancelled'",
        "'timed_out'", "'recovery_required'",
    )
    if all(value in sql for value in required):
        return
'''

if old not in text:
    raise SystemExit("MIGRATION_ANCHOR_NOT_FOUND")

source.write_text(text.replace(old, new, 1))

test_path = Path("tests/test_execution_gateway.py")
tests = test_path.read_text()

anchor = '''    def test_migration_is_idempotent(self):
        self.migrate(self.conn)
        self.migrate(self.conn)
'''

addition = '''    def test_migration_adds_nullable_executor_principal_id(self):
        self.migrate(self.conn)
        columns = {
            row[1]: row
            for row in self.conn.execute(
                "PRAGMA table_info(execution_records)"
            ).fetchall()
        }
        self.assertIn("executor_principal_id", columns)
        self.assertEqual(columns["executor_principal_id"][3], 0)

        row = self.conn.execute(
            "SELECT executor_id, executor_principal_id "
            "FROM execution_records WHERE execution_id='execution-1'"
        ).fetchone()
        self.assertEqual(row[0], "test-executor")
        self.assertIsNone(row[1])

    def test_migration_preserves_bound_principal_on_repeat(self):
        self.migrate(self.conn)
        self.conn.execute(
            "UPDATE execution_records SET executor_principal_id=? "
            "WHERE execution_id='execution-1'",
            ("principal-123",),
        )
        self.conn.commit()

        self.migrate(self.conn)

        self.assertEqual(
            self.conn.execute(
                "SELECT executor_principal_id FROM execution_records "
                "WHERE execution_id='execution-1'"
            ).fetchone()[0],
            "principal-123",
        )

'''

if anchor not in tests:
    raise SystemExit("TEST_ANCHOR_NOT_FOUND")

test_path.write_text(tests.replace(anchor, addition + anchor, 1))

print("SHADOW_SOURCE_UPDATED")
print("ADDITIVE_MIGRATION_AND_TESTS_ADDED")
PY

# Syntax check of the changed files
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py

echo "PY_COMPILE=PASS"
