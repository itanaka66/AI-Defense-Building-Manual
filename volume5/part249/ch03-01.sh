# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 249 — Chapter 3: Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && tmp="$(mktemp tests/.test_firewall_inspect_worker.XXXXXX)" && trap 'rm -f "$tmp"' EXIT && cat > "$tmp" <<'PY'
import base64
import json
import os
import sqlite3
import tempfile
import time
import unittest
from contextlib import contextmanager
from pathlib import Path
from unittest.mock import Mock, patch

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

from app.services import firewall_authorization_outbox as authorization_outbox
from app.services import firewall_claim_outbox as claim_outbox
from app.services import firewall_claim_transport as transport
from app.services import firewall_inspect_attempt as attempt_store
from app.services import firewall_inspect_evidence as verifier
from app.services import firewall_inspect_evidence_store as evidence_store


OPERATION_ID = "11111111-1111-4111-8111-111111111111"
EXECUTION_ID = "33333333-3333-4333-8333-333333333333"
CLAIM_ID = "22222222-2222-4222-8222-222222222222"
DIGEST = "a" * 64
JTI = "c" * 64
NONCE = "b" * 64


class TestInspectClaimWorker(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        root = Path(self.temp.name)
        self.db_path = root / "worker-test.db"
        self.key_path = root / "inspect-public.pem"
        self.now = int(time.time())
        self.private_key = Ed25519PrivateKey.generate()
        public_pem = self.private_key.public_key().public_bytes(
            serialization.Encoding.PEM,
            serialization.PublicFormat.SubjectPublicKeyInfo,
        )
        self.key_path.write_bytes(public_pem)
        os.chmod(self.key_path, 0o644)
        key_patch = patch.object(
            verifier.settings,
            "firewall_evidence_public_key_file",
            str(self.key_path),
        )
        key_patch.start()
        self.addCleanup(key_patch.stop)
        self._initialize_database()

    @contextmanager
    def _connection(self, db_path=None):
        conn = sqlite3.connect(self.db_path)
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA foreign_keys = ON")
        conn.execute("PRAGMA busy_timeout = 5000")
        try:
            with conn:
                yield conn
        finally:
            conn.close()

    def _initialize_database(self):
        with sqlite3.connect(self.db_path) as conn:
            conn.row_factory = sqlite3.Row
            conn.execute("PRAGMA foreign_keys = ON")
            conn.execute(
                "CREATE TABLE execution_records (execution_id TEXT PRIMARY KEY)"
            )
            conn.execute("BEGIN IMMEDIATE")
            authorization_outbox.initialize_schema(conn)
            conn.execute(
                "INSERT INTO execution_records VALUES (?)",
                (EXECUTION_ID,),
            )
            conn.execute(
                "INSERT INTO firewall_authorization_outbox "
                "(operation_id, execution_id, jti, token, request_digest, status, created_at) "
                "VALUES (?, ?, ?, ?, ?, 'registered', ?)",
                (
                    OPERATION_ID,
                    EXECUTION_ID,
                    JTI,
                    "test-token",
                    DIGEST,
                    "test-created",
                ),
            )
            claim_outbox.initialize_schema(conn)
            claim_outbox.enqueue_claim(
                conn,
                operation_id=OPERATION_ID,
                request_digest=DIGEST,
                claim_id=CLAIM_ID,
                created_at="test-created",
            )
            claim_outbox.claim_pending(
                conn,
                operation_id=OPERATION_ID,
                request_digest=DIGEST,
                attempted_at="test-attempted",
            )
            claim_outbox.mark_claimed(
                conn,
                operation_id=OPERATION_ID,
                request_digest=DIGEST,
                claim_id=CLAIM_ID,
                claimed_at=self.now - 1,
                lease_expires_at=self.now + 29,
                response_json="{}",
                now=self.now,
            )
            evidence_store.initialize_schema(conn)
            attempt_store.initialize_schema(conn)
            conn.commit()

    def _signed_response(self):
        payload = {
            "operation_id": OPERATION_ID,
            "request_digest": DIGEST,
            "claim_id": CLAIM_ID,
            "nonce": NONCE,
            "issued_at": self.now,
            "authorization": {
                "operation_id": OPERATION_ID,
                "request_digest": DIGEST,
                "claim": {"claim_id": CLAIM_ID},
            },
            "mutated": False,
            "effective_blocked": None,
            "authorization_state": "active",
            "claim_state": "active",
            "firewall_state": "set_present",
            "set_membership": False,
            "candidate_drop_rule": True,
            "remaining_seconds": 0,
            "snapshot": {
                "installed": True,
                "set_present": True,
                "rule_present": True,
                "membership": False,
                "remaining_seconds": 0,
                "effective_blocked": None,
                "mutated": False,
            },
        }
        canonical = json.dumps(
            payload,
            sort_keys=True,
            separators=(",", ":"),
            ensure_ascii=False,
            allow_nan=False,
        ).encode("utf-8")
        signature = self.private_key.sign(verifier.DOMAIN + canonical)
        envelope = {
            "protocol": verifier.PROTOCOL,
            "key_id": verifier.EXPECTED_KEY_ID,
            "payload": payload,
            "signature": base64.b64encode(signature).decode("ascii"),
        }
        return json.dumps(
            {
                "ok": True,
                "action": "inspect",
                "evidence": envelope,
                "mutated": False,
            },
            sort_keys=True,
            separators=(",", ":"),
            ensure_ascii=False,
        ).encode("utf-8")

    def _run_worker(self, inspect_mock, save_mock=None):
        with (
            patch.object(transport, "_db_connection", self._connection),
            patch.object(transport.time, "time", return_value=self.now),
            patch.object(transport, "inspect_claim_record", inspect_mock),
        ):
            if save_mock is None:
                return transport.inspect_claimed_without_evidence(
                    limit=10,
                    db_path=self.db_path,
                )
            with patch.object(transport, "save_verified_evidence", save_mock):
                return transport.inspect_claimed_without_evidence(
                    limit=10,
                    db_path=self.db_path,
                )

    def _rows(self):
        with self._connection() as conn:
            attempt = conn.execute(
                "SELECT * FROM firewall_inspect_attempts WHERE operation_id = ?",
                (OPERATION_ID,),
            ).fetchone()
            evidence = conn.execute(
                "SELECT * FROM firewall_inspect_evidence WHERE operation_id = ?",
                (OPERATION_ID,),
            ).fetchone()
            return attempt, evidence

    def test_worker_persists_verified_evidence_and_succeeds_attempt(self):
        inspect_mock = Mock(
            return_value={
                "raw_response": self._signed_response(),
                "verified_payload": {},
                "nonce": NONCE,
            }
        )
        result = self._run_worker(inspect_mock)
        self.assertEqual(
            result,
            {
                "selected": 1,
                "attempted": 1,
                "succeeded": 1,
                "failed": 0,
                "expired": 0,
                "blocked": 0,
                "unknown": 0,
            },
        )
        inspect_mock.assert_called_once()
        attempt, evidence = self._rows()
        self.assertEqual(attempt["status"], "succeeded")
        self.assertIsNotNone(evidence)
        with self._connection() as conn:
            verified = evidence_store.verify_stored_evidence(
                conn,
                operation_id=OPERATION_ID,
                request_digest=DIGEST,
                claim_id=CLAIM_ID,
                now=self.now,
            )
        self.assertEqual(verified["nonce"], NONCE)

    def test_inspect_failure_marks_attempt_failed_without_evidence(self):
        inspect_mock = Mock(
            side_effect=transport.FirewallClaimTransportError("test")
        )
        result = self._run_worker(inspect_mock)
        self.assertEqual(result["attempted"], 1)
        self.assertEqual(result["failed"], 1)
        self.assertEqual(result["unknown"], 0)
        attempt, evidence = self._rows()
        self.assertEqual(attempt["status"], "failed")
        self.assertEqual(attempt["failure_code"], "inspect_failed")
        self.assertIsNone(evidence)

    def test_evidence_persistence_failure_marks_attempt_failed(self):
        inspect_mock = Mock(
            return_value={
                "raw_response": self._signed_response(),
                "verified_payload": {},
                "nonce": NONCE,
            }
        )

        def reject_save(*args, **kwargs):
            raise RuntimeError("test persistence failure")

        result = self._run_worker(inspect_mock, reject_save)
        self.assertEqual(result["attempted"], 1)
        self.assertEqual(result["failed"], 1)
        self.assertEqual(result["unknown"], 0)
        attempt, evidence = self._rows()
        self.assertEqual(attempt["status"], "failed")
        self.assertEqual(
            attempt["failure_code"],
            "evidence_persistence_failed",
        )
        self.assertIsNone(evidence)


if __name__ == "__main__":
    unittest.main()
PY
python3 - "$tmp" <<'PY'
import ast
import sys
from pathlib import Path
source = Path(sys.argv[1]).read_text(encoding="utf-8")
ast.parse(source)
print("AST_PARSE_PASS")
PY
test ! -e tests/test_firewall_inspect_worker.py && mv "$tmp" tests/test_firewall_inspect_worker.py && trap - EXIT && echo TEST_FILE_CREATED && wc -l tests/test_firewall_inspect_worker.py
