# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 134 — Chapter 3: Adding Tests
# Section: 3.2 Foreign Keys Return Even on Failure
# Run on: VM 230
# Script 5 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add FK restoration on initialization failure to the existing rollback test
# Changes: only the shadow's tests/test_execution_gateway.py

cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
source = path.read_text()

old = '''        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "initialization-rollback-test.db"

            with (
                patch.object(analysis_history, "DB_PATH", db_path),
                patch.object(
                    execution_gateway,
                    "migrate_execution_schema",
                    side_effect=RuntimeError("injected migration failure"),
                ),
            ):
                with self.assertRaisesRegex(
                    RuntimeError, "injected migration failure"
                ):
                    analysis_history.initialize_database()

            conn = sqlite3.connect(db_path)
'''

new = '''        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "initialization-rollback-test.db"
            trace_statements = []
            original_connect = analysis_history._connect

            def traced_connect():
                conn = original_connect()
                conn.set_trace_callback(trace_statements.append)
                return conn

            with (
                patch.object(analysis_history, "DB_PATH", db_path),
                patch.object(
                    analysis_history,
                    "_connect",
                    side_effect=traced_connect,
                ),
                patch.object(
                    execution_gateway,
                    "migrate_execution_schema",
                    side_effect=RuntimeError("injected migration failure"),
                ),
            ):
                with self.assertRaisesRegex(
                    RuntimeError, "injected migration failure"
                ):
                    analysis_history.initialize_database()

            normalized_trace = [
                statement.strip().upper()
                for statement in trace_statements
            ]
            self.assertIn("PRAGMA FOREIGN_KEYS = OFF", normalized_trace)
            self.assertIn("PRAGMA FOREIGN_KEYS = ON", normalized_trace)
            self.assertLess(
                normalized_trace.index("PRAGMA FOREIGN_KEYS = OFF"),
                normalized_trace.index("PRAGMA FOREIGN_KEYS = ON"),
            )

            conn = sqlite3.connect(db_path)
'''

count = source.count(old)
if count != 1:
    raise SystemExit(
        f"Safety stop: target is not unique (count={count}). No changes made."
    )

path.write_text(source.replace(old, new, 1))
print("rollback_fk_restoration_assertion: added")
print("replacement_count:", count)
PY
