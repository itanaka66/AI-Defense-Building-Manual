# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 161 — Chapter 2: Tests
# Section: 2.1 Writing the Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && cat > tests/test_firewall_authorization_signer.py <<'PY'
import base64
import hashlib
import json
import sqlite3
import unittest
from contextlib import contextmanager
from unittest.mock import patch

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
from cryptography.hazmat.primitives import serialization

from app.services import firewall_authorization_signer as signer
from app.services.firewall_authorization_outbox import initialize_schema


class TestFirewallAuthorizationSigner(unittest.TestCase):
    def setUp(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.execute(
            "CREATE TABLE execution_records (execution_id TEXT PRIMARY KEY)"
        )
        self.conn.execute(
            "INSERT INTO execution_records (execution_id) VALUES (?)",
            ("22222222-2222-4222-8222-222222222222",),
        )
        self.conn.commit()
        self.conn.execute("BEGIN IMMEDIATE")
        initialize_schema(self.conn)

        self.private_key = Ed25519PrivateKey.generate()
        self.claimed = {
            "execution_id": "22222222-2222-4222-8222-222222222222",
            "approval_id": "33333333-3333-4333-8333-333333333333",
            "audit_id": "17",
            "action_type": "temporary_block_ip",
            "target_ip": "8.8.8.8",
            "ttl_seconds": 300,
        }

        @contextmanager
        def connection_context():
            with self.conn:
                yield self.conn

        self.connection_context = connection_context

        self.patches = [
            patch.object(signer, "_connection", self.connection_context),
            patch.object(signer, "_load_private_key", return_value=self.private_key),
            patch.object(
                signer,
                "claim_execution_for_authorization_in_transaction",
                return_value=dict(self.claimed),
            ),
        ]
        for item in self.patches:
            item.start()

    def tearDown(self):
        for item in reversed(self.patches):
            item.stop()
        if self.conn.in_transaction:
            self.conn.rollback()
        self.conn.close()

    def test_creates_verifiable_token_and_persists_outbox(self):
        result = signer.create_authorization_for_approved_proposal(
            proposal_id="11111111-1111-4111-8111-111111111111",
            executor_id="test-executor",
            executor_principal_id="principal-executor",
        )

        row = self.conn.execute(
            "SELECT * FROM firewall_authorization_outbox"
        ).fetchone()
        self.assertIsNotNone(row)
        self.assertEqual(row["operation_id"], result["operation_id"])
        self.assertEqual(row["execution_id"], result["execution_id"])
        self.assertEqual(row["status"], "pending")
        self.assertEqual(row["request_digest"], result["request_digest"])
        self.assertNotIn("token", result)

        envelope = json.loads(row["token"])
        payload = envelope["payload"]
        signature = base64.b64decode(envelope["signature"], validate=True)
        canonical = json.dumps(
            payload,
            sort_keys=True,
            separators=(",", ":"),
            ensure_ascii=False,
            allow_nan=False,
        ).encode("utf-8")
        self.private_key.public_key().verify(
            signature,
            b"FWAUTH1\n" + canonical,
        )

        self.assertEqual(payload["ip"], "8.8.8.8")
        self.assertEqual(payload["ttl"], 300)
        self.assertEqual(payload["approval_id"], self.claimed["approval_id"])
        self.assertEqual(payload["audit_id"], self.claimed["audit_id"])
        self.assertEqual(
            result["request_digest"],
            hashlib.sha256(canonical).hexdigest(),
        )

    def test_unsupported_action_rolls_back_claim_transaction(self):
        self.claimed["action_type"] = "unsupported_action"

        with self.assertRaises(signer.FirewallAuthorizationSigningError):
            signer.create_authorization_for_approved_proposal(
                proposal_id="11111111-1111-4111-8111-111111111111",
                executor_id="test-executor",
                executor_principal_id="principal-executor",
            )

        count = self.conn.execute(
            "SELECT COUNT(*) FROM firewall_authorization_outbox"
        ).fetchone()[0]
        self.assertEqual(count, 0)
        self.assertFalse(self.conn.in_transaction)

    def test_invalid_target_ip_rolls_back_transaction(self):
        self.claimed["target_ip"] = "192.168.1.10"

        with self.assertRaises(signer.FirewallAuthorizationSigningError):
            signer.create_authorization_for_approved_proposal(
                proposal_id="11111111-1111-4111-8111-111111111111",
                executor_id="test-executor",
                executor_principal_id="principal-executor",
            )

        count = self.conn.execute(
            "SELECT COUNT(*) FROM firewall_authorization_outbox"
        ).fetchone()[0]
        self.assertEqual(count, 0)
        self.assertFalse(self.conn.in_transaction)


if __name__ == "__main__":
    unittest.main()
PY
