# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 246 — Chapter 2: Dedicated Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && test ! -e tests/test_firewall_inspect_evidence_store.py && cat > tests/test_firewall_inspect_evidence_store.py <<'PY'
import base64
import hashlib
import json
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

from app.services import firewall_authorization_outbox as authorization
from app.services import firewall_claim_outbox as claims
from app.services import firewall_inspect_evidence as verifier
from app.services import firewall_inspect_evidence_store as store


class TestFirewallInspectEvidenceStore(unittest.TestCase):
    OPERATION_ID = "11111111-1111-4111-8111-111111111111"
    EXECUTION_ID = "33333333-3333-4333-8333-333333333333"
    CLAIM_ID = "22222222-2222-4222-8222-222222222222"
    DIGEST = "a" * 64
    NONCE = "b" * 64
    NOW = 1800000000

    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(prefix="inspect-store-test-")
        self.key_path = Path(self.temp_dir.name) / "public.pem"
        self.private_key = Ed25519PrivateKey.generate()
        public_pem = self.private_key.public_key().public_bytes(
            serialization.Encoding.PEM,
            serialization.PublicFormat.SubjectPublicKeyInfo,
        )
        self.key_path.write_bytes(public_pem)
        self.key_path.chmod(0o644)
        self.key_patch = patch.object(
            verifier.settings,
            "firewall_evidence_public_key_file",
            str(self.key_path),
        )
        self.key_patch.start()

        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.execute(
            "CREATE TABLE execution_records (execution_id TEXT PRIMARY KEY)"
        )
        self.conn.execute(
            "INSERT INTO execution_records VALUES (?)",
            (self.EXECUTION_ID,),
        )
        self.conn.commit()

        self.conn.execute("BEGIN IMMEDIATE")
        authorization.initialize_schema(self.conn)
        claims.initialize_schema(self.conn)
        store.initialize_schema(self.conn)

        self.conn.execute(
            """
            INSERT INTO firewall_authorization_outbox (
                operation_id, execution_id, jti, token, request_digest,
                status, created_at, registered_at, response_json
            ) VALUES (?, ?, ?, ?, ?, 'registered', ?, ?, ?)
            """,
            (
                self.OPERATION_ID,
                self.EXECUTION_ID,
                "c" * 64,
                "{}",
                self.DIGEST,
                "2026-12-20T00:00:00Z",
                "2026-12-20T00:00:01Z",
                "{}",
            ),
        )
        claims.enqueue_claim(
            self.conn,
            operation_id=self.OPERATION_ID,
            request_digest=self.DIGEST,
            claim_id=self.CLAIM_ID,
            created_at="2026-12-20T00:00:02Z",
        )
        self.conn.commit()

        self.conn.execute("BEGIN IMMEDIATE")
        claims.claim_pending(
            self.conn,
            operation_id=self.OPERATION_ID,
            request_digest=self.DIGEST,
            attempted_at="2026-12-20T00:00:03Z",
        )
        self.assertTrue(
            claims.mark_claimed(
                self.conn,
                operation_id=self.OPERATION_ID,
                request_digest=self.DIGEST,
                claim_id=self.CLAIM_ID,
                claimed_at=self.NOW,
                lease_expires_at=self.NOW + 30,
                response_json="{}",
                now=self.NOW + 1,
            )
        )
        self.conn.commit()

    def tearDown(self):
        if self.conn.in_transaction:
            self.conn.rollback()
        self.conn.close()
        self.key_patch.stop()
        self.temp_dir.cleanup()

    def make_response(self):
        payload = {
            "operation_id": self.OPERATION_ID,
            "request_digest": self.DIGEST,
            "claim_id": self.CLAIM_ID,
            "nonce": self.NONCE,
            "issued_at": self.NOW,
            "authorization": {
                "operation_id": self.OPERATION_ID,
                "request_digest": self.DIGEST,
                "claim": {"claim_id": self.CLAIM_ID},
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
        ).encode("utf-8")

    def save(self, raw=None, verified_at=None):
        return store.save_verified_evidence(
            self.conn,
            operation_id=self.OPERATION_ID,
            request_digest=self.DIGEST,
            claim_id=self.CLAIM_ID,
            nonce=self.NONCE,
            raw_response=self.make_response() if raw is None else raw,
            verified_at=self.NOW + 1 if verified_at is None else verified_at,
        )

    def test_saves_and_reverifies_signed_evidence(self):
        self.conn.execute("BEGIN IMMEDIATE")
        row = self.save()
        self.assertEqual(row["operation_id"], self.OPERATION_ID)
        self.assertEqual(row["claim_id"], self.CLAIM_ID)
        self.assertEqual(row["raw_sha256"], hashlib.sha256(
            self.make_response()
        ).hexdigest())
        self.conn.commit()

        payload = store.verify_stored_evidence(
            self.conn,
            operation_id=self.OPERATION_ID,
            request_digest=self.DIGEST,
            claim_id=self.CLAIM_ID,
            now=self.NOW + 2,
        )
        self.assertEqual(payload["nonce"], self.NONCE)
        self.assertIs(payload["mutated"], False)

    def test_rejects_save_after_claim_lease_expiry(self):
        self.conn.execute("BEGIN IMMEDIATE")
        with self.assertRaises(store.FirewallInspectEvidenceStoreError):
            self.save(verified_at=self.NOW + 30)
        self.conn.rollback()
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM firewall_inspect_evidence"
            ).fetchone()[0],
            0,
        )

    def test_rejects_save_when_authorization_is_not_registered(self):
        self.conn.execute("BEGIN IMMEDIATE")
        self.conn.execute(
            "UPDATE firewall_authorization_outbox SET status = 'expired' "
            "WHERE operation_id = ?",
            (self.OPERATION_ID,),
        )
        with self.assertRaises(store.FirewallInspectEvidenceStoreError):
            self.save()
        self.conn.rollback()

    def test_rejects_tampered_raw_response(self):
        self.conn.execute("BEGIN IMMEDIATE")
        row = self.save()
        self.conn.commit()

        self.conn.execute(
            "DROP TRIGGER firewall_inspect_evidence_no_update"
        )
        self.conn.execute(
            "UPDATE firewall_inspect_evidence SET raw_response = ? "
            "WHERE evidence_id = ?",
            (sqlite3.Binary(b"tampered"), row["evidence_id"]),
        )
        with self.assertRaises(store.FirewallInspectEvidenceStoreError):
            store.verify_stored_evidence(
                self.conn,
                operation_id=self.OPERATION_ID,
                request_digest=self.DIGEST,
                claim_id=self.CLAIM_ID,
                now=self.NOW + 2,
            )

    def test_evidence_rows_are_immutable(self):
        self.conn.execute("BEGIN IMMEDIATE")
        row = self.save()
        self.conn.commit()

        with self.assertRaises(sqlite3.IntegrityError):
            self.conn.execute(
                "UPDATE firewall_inspect_evidence SET verified_at = ? "
                "WHERE evidence_id = ?",
                (self.NOW + 2, row["evidence_id"]),
            )
        with self.assertRaises(sqlite3.IntegrityError):
            self.conn.execute(
                "DELETE FROM firewall_inspect_evidence WHERE evidence_id = ?",
                (row["evidence_id"],),
            )


if __name__ == "__main__":
    unittest.main()
PY
venv/bin/python - <<'PY'
import ast
from pathlib import Path

path = Path("tests/test_firewall_inspect_evidence_store.py")
source = path.read_text(encoding="utf-8")
ast.parse(source, filename=str(path))
compile(source, str(path), "exec")
print("TEST_FILE_CREATED")
print("AST_PARSE_PASS")
print("COMPILE_PASS")
print("LINES", len(source.splitlines()))
PY
