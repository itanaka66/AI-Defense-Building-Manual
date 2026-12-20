# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 250 — Chapter 2: Already-Attempted Claims
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
import ast
import shutil
from pathlib import Path

path = Path("tests/test_firewall_inspect_worker.py")
source = path.read_text(encoding="utf-8")

marker = "    def test_worker_persists_verified_evidence_and_succeeds_attempt(self):\n"
method = '''    def test_existing_attempt_does_not_starve_later_valid_claim(self):
        later_operation = "44444444-4444-4444-8444-444444444444"
        later_execution = "55555555-5555-4555-8555-555555555555"
        later_claim = "66666666-6666-4666-8666-666666666666"
        later_digest = "d" * 64

        with self._connection() as conn:
            conn.execute("BEGIN IMMEDIATE")
            attempt_store.start_attempt(
                conn,
                operation_id=OPERATION_ID,
                request_digest=DIGEST,
                claim_id=CLAIM_ID,
                started_at=self.now,
            )
            conn.execute(
                "INSERT INTO execution_records VALUES (?)",
                (later_execution,),
            )
            conn.execute(
                "INSERT INTO firewall_authorization_outbox "
                "(operation_id, execution_id, jti, token, request_digest, status, created_at) "
                "VALUES (?, ?, ?, ?, ?, 'registered', ?)",
                (
                    later_operation,
                    later_execution,
                    "e" * 64,
                    "later-test-token",
                    later_digest,
                    "later-created",
                ),
            )
            claim_outbox.enqueue_claim(
                conn,
                operation_id=later_operation,
                request_digest=later_digest,
                claim_id=later_claim,
                created_at="later-created",
            )
            claim_outbox.claim_pending(
                conn,
                operation_id=later_operation,
                request_digest=later_digest,
                attempted_at="later-attempted",
            )
            claim_outbox.mark_claimed(
                conn,
                operation_id=later_operation,
                request_digest=later_digest,
                claim_id=later_claim,
                claimed_at=self.now - 1,
                lease_expires_at=self.now + 29,
                response_json="{}",
                now=self.now,
            )
            conn.commit()

        inspect_mock = Mock(
            return_value={
                "raw_response": self._signed_response_for(
                    later_operation,
                    later_digest,
                    later_claim,
                ),
                "verified_payload": {},
                "nonce": NONCE,
            }
        )
        result = self._run_worker(inspect_mock, limit=1)

        self.assertEqual(result["attempted"], 1)
        self.assertEqual(result["succeeded"], 1)
        inspect_mock.assert_called_once()
        self.assertEqual(
            inspect_mock.call_args.args[0]["operation_id"],
            later_operation,
        )

'''
assert source.count(marker) == 1, "test insertion marker mismatch"
assert "test_existing_attempt_does_not_starve_later_valid_claim" not in source
updated = source.replace(marker, method + marker)
ast.parse(updated)

backup = path.with_name(path.name + ".bak-existing-attempt-starvation")
assert not backup.exists(), f"backup already exists: {backup}"
shutil.copy2(path, backup)

tmp = path.with_name(path.name + ".tmp")
tmp.write_text(updated, encoding="utf-8")
ast.parse(tmp.read_text(encoding="utf-8"))
tmp.replace(path)

print("BACKUP_CREATED", backup.name)
print("EXISTING_ATTEMPT_STARVATION_TEST_ADDED")
print("AST_PARSE_PASS")
print("LINES", len(updated.splitlines()))
PY
