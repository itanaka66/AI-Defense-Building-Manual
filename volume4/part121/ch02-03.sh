# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 121 — Chapter 2: Migrating the Execution Records
# Section: 2.2 Adding Tests
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add an automated test that the outer transaction is kept
# Changes: yes (only the shadow's tests/test_execution_gateway.py; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
source = path.read_text()

anchor = '''    def test_failed_migration_rolls_back(self):
'''
if source.count(anchor) != 1:
    raise SystemExit("Expected exactly one insertion anchor")

addition = '''    def test_migration_preserves_caller_transaction(self):
        self.conn.execute("BEGIN IMMEDIATE")

        self.migrate(self.conn)

        self.assertTrue(self.conn.in_transaction)
        columns = {
            row[1]
            for row in self.conn.execute(
                "PRAGMA table_info(execution_records)"
            ).fetchall()
        }
        self.assertIn("executor_principal_id", columns)

        self.conn.rollback()

        columns_after_rollback = {
            row[1]
            for row in self.conn.execute(
                "PRAGMA table_info(execution_records)"
            ).fetchall()
        }
        self.assertNotIn("executor_principal_id", columns_after_rollback)

    def test_failed_migration_preserves_caller_transaction(self):
        self.conn.execute("""
            CREATE TABLE execution_records_new (
                collision INTEGER
            )
        """)
        self.conn.commit()
        self.conn.execute("BEGIN IMMEDIATE")

        with self.assertRaises(self.sqlite3.OperationalError):
            self.migrate(self.conn)

        self.assertTrue(self.conn.in_transaction)
        columns = {
            row[1]
            for row in self.conn.execute(
                "PRAGMA table_info(execution_records)"
            ).fetchall()
        }
        self.assertIn("executor_principal_id", columns)

        self.conn.rollback()

        columns_after_rollback = {
            row[1]
            for row in self.conn.execute(
                "PRAGMA table_info(execution_records)"
            ).fetchall()
        }
        self.assertNotIn("executor_principal_id", columns_after_rollback)

'''
source = source.replace(anchor, addition + anchor, 1)
path.write_text(source)
print("CALLER_TRANSACTION_TESTS_ADDED")
PY

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_execution_gateway.TestExecutionStateMigration -v
