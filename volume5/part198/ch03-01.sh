# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 198 — Chapter 3: Taking a Right at the Same Time
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
from pathlib import Path

path = Path("tests/test_firewall_claim_concurrency.py")
if path.exists():
    raise SystemExit("TEST_FILE_ALREADY_EXISTS")

source = '''import sqlite3
import tempfile
import threading
import unittest
from pathlib import Path

from app.services.firewall_claim_outbox import (
    FirewallClaimOutboxError,
    claim_pending,
    enqueue_claim,
    initialize_schema,
)


class TestClaimConcurrency(unittest.TestCase):
    def test_two_connections_cannot_claim_same_pending_operation(self):
        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "claim-concurrency.db"
            operation_id = "11111111-1111-4111-8111-111111111111"
            claim_id = "22222222-2222-4222-8222-222222222222"
            digest = "a" * 64

            conn = sqlite3.connect(db_path)
            conn.row_factory = sqlite3.Row
            conn.execute("PRAGMA foreign_keys=ON")
            conn.execute(
                "CREATE TABLE firewall_authorization_outbox ("
                "operation_id TEXT PRIMARY KEY, request_digest TEXT, status TEXT)"
            )
            conn.execute(
                "INSERT INTO firewall_authorization_outbox VALUES (?, ?, ?)",
                (operation_id, digest, "registered"),
            )
            conn.commit()
            conn.execute("BEGIN IMMEDIATE")
            initialize_schema(conn)
            enqueue_claim(
                conn,
                operation_id=operation_id,
                request_digest=digest,
                claim_id=claim_id,
                created_at="2026-12-15T00:00:00Z",
            )
            conn.commit()
            conn.close()

            barrier = threading.Barrier(3)
            outcomes = []
            outcome_lock = threading.Lock()

            def worker(attempted_at):
                db = sqlite3.connect(db_path, timeout=5)
                db.row_factory = sqlite3.Row
                db.execute("PRAGMA foreign_keys=ON")
                db.execute("PRAGMA busy_timeout=5000")
                try:
                    barrier.wait(timeout=5)
                    db.execute("BEGIN IMMEDIATE")
                    claim_pending(
                        db,
                        operation_id=operation_id,
                        request_digest=digest,
                        attempted_at=attempted_at,
                    )
                    db.commit()
                    outcome = "success"
                except FirewallClaimOutboxError:
                    db.rollback()
                    outcome = "conflict"
                except Exception:
                    db.rollback()
                    raise
                finally:
                    db.close()
                with outcome_lock:
                    outcomes.append(outcome)

            threads = [
                threading.Thread(target=worker, args=("2026-12-15T00:01:00Z",)),
                threading.Thread(target=worker, args=("2026-12-15T00:02:00Z",)),
            ]
            for thread in threads:
                thread.start()
            barrier.wait(timeout=5)
            for thread in threads:
                thread.join(timeout=10)

            self.assertTrue(all(not thread.is_alive() for thread in threads))
            self.assertCountEqual(outcomes, ["success", "conflict"])

            check = sqlite3.connect(db_path)
            row = check.execute(
                "SELECT status FROM firewall_claim_outbox WHERE operation_id = ?",
                (operation_id,),
            ).fetchone()
            check.close()
            self.assertEqual(row[0], "unknown")


if __name__ == "__main__":
    unittest.main()
'''
ast.parse(source)
path.write_text(source)
print("SOURCE_CREATED", path)
print("AST_PARSE_PASS")
PY
