# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 245 — Chapter 3: Checking the Separation
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
import os
from pathlib import Path

path = Path("tests/test_firewall_claim_transport_integration.py")
source = path.read_text(encoding="utf-8")

marker = '\n\nif __name__ == "__main__":\n'
assert source.count(marker) == 1

addition = '''

    def test_explicit_db_path_send_never_uses_default_connection(self):
        with patch.object(
            transport,
            "_connection",
            side_effect=AssertionError("default database connection attempted"),
        ), patch.object(
            transport,
            "_send_claim_record",
            side_effect=transport.FirewallClaimTransportError(
                "simulated transport timeout"
            ),
        ) as send_claim:
            result = transport.send_pending_claims(db_path=self.db_path)

        self.assertEqual(result["selected"], 1)
        self.assertEqual(result["attempted"], 1)
        self.assertEqual(result["unknown"], 1)
        send_claim.assert_called_once()

        with self._connection() as conn:
            row = conn.execute(
                "SELECT status FROM firewall_claim_outbox "
                "WHERE operation_id = ?",
                (OPERATION_ID,),
            ).fetchone()

        self.assertEqual(row["status"], "unknown")

    def test_explicit_db_path_reconcile_never_uses_default_connection(self):
        with self._connection() as conn:
            conn.execute("BEGIN IMMEDIATE")
            claim_outbox.claim_pending(
                conn,
                operation_id=OPERATION_ID,
                request_digest=DIGEST,
                attempted_at="2026-12-16T00:01:00+00:00",
            )
            conn.commit()

        with patch.object(
            transport,
            "_connection",
            side_effect=AssertionError("default database connection attempted"),
        ), patch.object(
            transport,
            "_lookup_claim_record",
            return_value=self._lookup_response(),
        ) as lookup_claim, patch.object(
            transport, "_send_claim_record"
        ) as resend_claim, patch.object(
            transport.time, "time", return_value=CLAIMED_AT + 1
        ):
            result = transport.reconcile_unknown_claims(
                db_path=self.db_path
            )

        self.assertEqual(result["selected"], 1)
        self.assertEqual(result["confirmed"], 1)
        self.assertEqual(result["unknown"], 0)
        self.assertEqual(result["failed"], 0)
        lookup_claim.assert_called_once()
        resend_claim.assert_not_called()

        with self._connection() as conn:
            row = conn.execute(
                "SELECT status, claimed_at, lease_expires_at "
                "FROM firewall_claim_outbox WHERE operation_id = ?",
                (OPERATION_ID,),
            ).fetchone()

        self.assertEqual(row["status"], "claimed")
        self.assertEqual(row["claimed_at"], CLAIMED_AT)
        self.assertEqual(row["lease_expires_at"], CLAIMED_AT + 30)
'''

source = source.replace(marker, addition + marker, 1)
ast.parse(source)

backup = path.with_name(path.name + ".bak-explicit-db-integration")
temporary = path.with_name(path.name + ".tmp-explicit-db-integration")
assert not backup.exists()
assert not temporary.exists()

backup.write_text(path.read_text(encoding="utf-8"), encoding="utf-8")
try:
    with temporary.open("x", encoding="utf-8") as stream:
        stream.write(source)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temporary, path)
except Exception:
    temporary.unlink(missing_ok=True)
    raise

print("EXPLICIT_DB_INTEGRATION_TESTS_ADDED=2")
print("AST_PARSE_PASS")
print(f"BACKUP={backup}")
PY
