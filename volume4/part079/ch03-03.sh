# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 79 — Chapter 3: Adding Execution States
# Section: 3.3 Building the Migration and Testing It on a Temporary DB
# Run on: VM 230
# Script 3 of chapter 3 in this part

sudo -i
cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPLY EXECUTION STATE MIGRATION ====="
python3 - <<'PY'
from pathlib import Path

gateway = Path("app/services/execution_gateway.py")
history = Path("app/services/analysis_history.py")
tests = Path("tests/test_execution_gateway.py")

s = gateway.read_text()

old_status = """    status TEXT NOT NULL CHECK (
        status IN ('claimed', 'executing', 'succeeded', 'failed')
    ),"""
new_status = """    status TEXT NOT NULL CHECK (
        status IN (
            'claimed', 'executing', 'cancel_requested', 'cancelled',
            'timed_out', 'recovery_required', 'succeeded', 'failed'
        )
    ),"""

if old_status not in s:
    raise SystemExit("STOP: original execution status constraint not found")
s = s.replace(old_status, new_status, 1)

marker = "\ndef _validate_uuid("
if marker not in s:
    raise SystemExit("STOP: migration insertion point not found")

migration = '''

def migrate_execution_schema(conn: sqlite3.Connection) -> None:
    """Safely extend execution status constraints while preserving all rows."""
    conn.execute("PRAGMA foreign_keys = ON")

    table = conn.execute(
        "SELECT sql FROM sqlite_master "
        "WHERE type = 'table' AND name = 'execution_records'"
    ).fetchone()

    if table is None:
        conn.execute(EXECUTION_SCHEMA)
        return

    sql = (table[0] or "").lower()
    required = (
        "'cancel_requested'", "'cancelled'",
        "'timed_out'", "'recovery_required'",
    )
    if all(value in sql for value in required):
        return

    columns = (
        "execution_id, proposal_id, executor_id, action_type, "
        "target_ip, ttl_seconds, status, claimed_at, started_at, completed_at"
    )

    new_table_sql = EXECUTION_SCHEMA.replace(
        "CREATE TABLE IF NOT EXISTS execution_records",
        "CREATE TABLE execution_records_new",
        1,
    )

    try:
        conn.execute("BEGIN IMMEDIATE")
        conn.execute(new_table_sql)
        conn.execute(
            f"INSERT INTO execution_records_new ({columns}) "
            f"SELECT {columns} FROM execution_records"
        )
        conn.execute("DROP TABLE execution_records")
        conn.execute(
            "ALTER TABLE execution_records_new RENAME TO execution_records"
        )

        violations = conn.execute("PRAGMA foreign_key_check").fetchall()
        if violations:
            raise ExecutionIntegrityError(
                "Foreign-key violations detected during execution migration"
            )

        conn.commit()
    except Exception:
        conn.rollback()
        raise

'''
s = s.replace(marker, migration + marker, 1)
gateway.write_text(s)

h = history.read_text()
old_import = "    from app.services.execution_gateway import EXECUTION_SCHEMA"
new_import = "    from app.services.execution_gateway import migrate_execution_schema"
if old_import not in h:
    raise SystemExit("STOP: expected execution schema import not found")
h = h.replace(old_import, new_import, 1)

old_call = "        conn.executescript(EXECUTION_SCHEMA)"
if old_call not in h:
    raise SystemExit("STOP: expected execution schema initialization not found")
h = h.replace(old_call, "        migrate_execution_schema(conn)", 1)
history.write_text(h)

test_text = r'''

class TestExecutionStateMigration(unittest.TestCase):
    def setUp(self):
        import sqlite3
        from app.services.execution_gateway import migrate_execution_schema

        self.sqlite3 = sqlite3
        self.migrate = migrate_execution_schema
        self.conn = sqlite3.connect(":memory:")
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.executescript("""
            CREATE TABLE action_proposals (
                proposal_id TEXT PRIMARY KEY
            );
            CREATE TABLE execution_records (
                execution_id TEXT PRIMARY KEY,
                proposal_id TEXT NOT NULL UNIQUE,
                executor_id TEXT NOT NULL,
                action_type TEXT NOT NULL,
                target_ip TEXT,
                ttl_seconds INTEGER,
                status TEXT NOT NULL CHECK (
                    status IN ('claimed', 'executing', 'succeeded', 'failed')
                ),
                claimed_at TEXT NOT NULL,
                started_at TEXT,
                completed_at TEXT,
                FOREIGN KEY (proposal_id)
                    REFERENCES action_proposals(proposal_id)
            );
            INSERT INTO action_proposals VALUES ('proposal-1');
            INSERT INTO execution_records VALUES (
                'execution-1', 'proposal-1', 'test-executor',
                'notify', NULL, NULL, 'succeeded',
                '2026-01-01T00:00:00+00:00',
                '2026-01-01T00:00:01+00:00',
                '2026-01-01T00:00:02+00:00'
            );
        """)

    def tearDown(self):
        self.conn.close()

    def test_migration_preserves_existing_record(self):
        self.migrate(self.conn)
        row = self.conn.execute(
            "SELECT * FROM execution_records WHERE execution_id='execution-1'"
        ).fetchone()
        self.assertEqual(row[0], "execution-1")
        self.assertEqual(row[6], "succeeded")
        self.assertEqual(row[7], "2026-01-01T00:00:00+00:00")
        self.assertEqual(row[8], "2026-01-01T00:00:01+00:00")
        self.assertEqual(row[9], "2026-01-01T00:00:02+00:00")

    def test_new_states_are_accepted(self):
        self.migrate(self.conn)
        for state in (
            "cancel_requested", "cancelled",
            "timed_out", "recovery_required",
        ):
            self.conn.execute(
                "UPDATE execution_records SET status=? "
                "WHERE execution_id='execution-1'",
                (state,),
            )
            self.assertEqual(
                self.conn.execute(
                    "SELECT status FROM execution_records "
                    "WHERE execution_id='execution-1'"
                ).fetchone()[0],
                state,
            )

    def test_invalid_state_is_rejected(self):
        self.migrate(self.conn)
        with self.assertRaises(self.sqlite3.IntegrityError):
            self.conn.execute(
                "UPDATE execution_records SET status='invalid' "
                "WHERE execution_id='execution-1'"
            )

    def test_migration_is_idempotent(self):
        self.migrate(self.conn)
        self.migrate(self.conn)
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM execution_records"
            ).fetchone()[0],
            1,
        )

    def test_foreign_key_integrity_is_preserved(self):
        self.migrate(self.conn)
        self.assertEqual(
            self.conn.execute("PRAGMA foreign_key_check").fetchall(),
            [],
        )

    def test_failed_migration_rolls_back(self):
        self.conn.execute("""
            CREATE TABLE execution_records_new (
                collision INTEGER
            )
        """)
        self.conn.commit()

        with self.assertRaises(self.sqlite3.OperationalError):
            self.migrate(self.conn)

        row = self.conn.execute(
            "SELECT status FROM execution_records "
            "WHERE execution_id='execution-1'"
        ).fetchone()
        self.assertEqual(row[0], "succeeded")

        original = self.conn.execute(
            "SELECT sql FROM sqlite_master "
            "WHERE type='table' AND name='execution_records'"
        ).fetchone()[0]
        self.assertIn("'failed'", original)
        self.assertNotIn("'cancelled'", original)
'''

existing = tests.read_text()
if "class TestExecutionStateMigration" in existing:
    raise SystemExit("STOP: migration tests already exist; no test changes made")
tests.write_text(existing + test_text)

print("SOURCE_CHANGES=APPLIED")
print("FILES=3")
PY

if [ $? -ne 0 ]; then
    echo "PATCH_FAILED"
    exit 1
fi

echo
echo "===== 2. COMPILE CHECK ====="
venv/bin/python -m py_compile \
    app/services/execution_gateway.py \
    app/services/analysis_history.py \
    tests/test_execution_gateway.py || exit 1

echo
echo "===== 3. TARGETED MIGRATION TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest \
    tests.test_execution_gateway.TestExecutionStateMigration -v || exit 1

echo
echo "===== 4. TARGETED EXECUTION GATEWAY TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest \
    tests.test_execution_gateway -v || exit 1

echo
echo "===== 5. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover \
    -s tests -p 'test_*.py' -v
