# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 164 — Chapter 2: The Sending Process
# Section: 2.4 Integration Tests
# Run on: VM 230
# Script 7 of chapter 2 in this part

cat > /opt/ai-defense-manager/tests/test_firewall_authorization_transport_integration.py <<'PY'
import json
import sqlite3
import subprocess
import tempfile
import unittest
from contextlib import contextmanager
from pathlib import Path
from unittest.mock import patch

from app.services import firewall_authorization_transport as transport
from app.services.firewall_authorization_outbox import (
    enqueue_authorization,
    initialize_schema,
)


OPERATION_ID = "11111111-1111-4111-8111-111111111111"
EXECUTION_ID = "22222222-2222-4222-8222-222222222222"
DIGEST = "b" * 64
TOKEN = "stored-signed-token"


class TestFirewallAuthorizationTransportIntegration(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory()
        self.db_path = Path(self.temp_dir.name) / "outbox.db"

        conn = sqlite3.connect(self.db_path)
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA foreign_keys = ON")
        conn.execute(
            "CREATE TABLE execution_records (execution_id TEXT PRIMARY KEY)"
        )
        conn.execute(
            "INSERT INTO execution_records (execution_id) VALUES (?)",
            (EXECUTION_ID,),
        )
        conn.commit()
        conn.execute("BEGIN IMMEDIATE")
        initialize_schema(conn)
        enqueue_authorization(
            conn,
            operation_id=OPERATION_ID,
            execution_id=EXECUTION_ID,
            jti="a" * 64,
            token=TOKEN,
            request_digest=DIGEST,
            created_at="2026-12-12T00:00:00Z",
        )
        conn.commit()
        conn.close()

        @contextmanager
        def temporary_connection():
            connection = sqlite3.connect(self.db_path)
            connection.row_factory = sqlite3.Row
            connection.execute("PRAGMA foreign_keys = ON")
            try:
                yield connection
                if connection.in_transaction:
                    connection.commit()
            except Exception:
                if connection.in_transaction:
                    connection.rollback()
                raise
            finally:
                connection.close()

        self.connection_factory = temporary_connection

    def tearDown(self):
        self.temp_dir.cleanup()

    def read_record(self):
        conn = sqlite3.connect(self.db_path)
        conn.row_factory = sqlite3.Row
        try:
            return dict(
                conn.execute(
                    "SELECT * FROM firewall_authorization_outbox WHERE operation_id = ?",
                    (OPERATION_ID,),
                ).fetchone()
            )
        finally:
            conn.close()

    def response(self, **overrides):
        value = {
            "ok": True,
            "action": "authorize",
            "operation_id": OPERATION_ID,
            "status": "authorized",
            "expires_at": 1797033900,
            "request_digest": DIGEST,
            "mutated": False,
        }
        value.update(overrides)
        return json.dumps(value, separators=(",", ":")).encode("utf-8")

    @patch.object(transport, "_connection")
    @patch.object(transport.subprocess, "run")
    def test_success_registers_outbox_record(self, run, connection):
        connection.side_effect = self.connection_factory
        run.return_value = subprocess.CompletedProcess(
            args=[], returncode=0, stdout=self.response(), stderr=b""
        )

        result = transport.send_pending_authorizations()

        self.assertEqual(result, {"selected": 1, "registered": 1, "failed": 0})
        record = self.read_record()
        self.assertEqual(record["status"], "registered")
        self.assertEqual(record["token"], TOKEN)
        self.assertEqual(record["request_digest"], DIGEST)
        self.assertIsNotNone(record["registered_at"])
        self.assertIsNotNone(record["response_json"])
        request = json.loads(run.call_args.kwargs["input"])
        self.assertEqual(request, {"action": "authorize", "token": TOKEN})

    @patch.object(transport, "_connection")
    @patch.object(transport.subprocess, "run")
    def test_timeout_keeps_record_pending(self, run, connection):
        connection.side_effect = self.connection_factory
        run.side_effect = subprocess.TimeoutExpired(
            cmd=transport.SSH_BINARY, timeout=transport.SSH_TIMEOUT_SECONDS
        )

        result = transport.send_pending_authorizations()

        self.assertEqual(result, {"selected": 1, "registered": 0, "failed": 1})
        record = self.read_record()
        self.assertEqual(record["status"], "pending")
        self.assertEqual(record["token"], TOKEN)
        self.assertIsNone(record["registered_at"])

    @patch.object(transport, "_connection")
    @patch.object(transport.subprocess, "run")
    def test_invalid_response_keeps_record_pending(self, run, connection):
        connection.side_effect = self.connection_factory
        run.return_value = subprocess.CompletedProcess(
            args=[], returncode=0, stdout=b'{"ok":true}', stderr=b""
        )

        result = transport.send_pending_authorizations()

        self.assertEqual(result, {"selected": 1, "registered": 0, "failed": 1})
        record = self.read_record()
        self.assertEqual(record["status"], "pending")
        self.assertEqual(record["token"], TOKEN)
        self.assertIsNone(record["registered_at"])

    @patch.object(transport, "_connection")
    @patch.object(transport.subprocess, "run")
    def test_retry_after_registered_does_not_resend(self, run, connection):
        connection.side_effect = self.connection_factory
        run.return_value = subprocess.CompletedProcess(
            args=[], returncode=0, stdout=self.response(), stderr=b""
        )

        first = transport.send_pending_authorizations()
        second = transport.send_pending_authorizations()

        self.assertEqual(first, {"selected": 1, "registered": 1, "failed": 0})
        self.assertEqual(second, {"selected": 0, "registered": 0, "failed": 0})
        self.assertEqual(run.call_count, 1)
        self.assertEqual(self.read_record()["status"], "registered")


if __name__ == "__main__":
    unittest.main()
PY
