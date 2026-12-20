# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 250 — Chapter 1: Expired Claims
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
import ast
import shutil
from pathlib import Path

path = Path("tests/test_firewall_inspect_worker.py")
source = path.read_text(encoding="utf-8")

old_helper = '''    def _run_worker(self, inspect_mock, save_mock=None):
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
'''

new_helper = '''    def _run_worker(self, inspect_mock, save_mock=None, limit=10):
        with (
            patch.object(transport, "_db_connection", self._connection),
            patch.object(transport.time, "time", return_value=self.now),
            patch.object(transport, "inspect_claim_record", inspect_mock),
        ):
            if save_mock is None:
                return transport.inspect_claimed_without_evidence(
                    limit=limit,
                    db_path=self.db_path,
                )
            with patch.object(transport, "save_verified_evidence", save_mock):
                return transport.inspect_claimed_without_evidence(
                    limit=limit,
                    db_path=self.db_path,
                )
'''

test_method = '''    def test_expired_old_claim_does_not_starve_later_valid_claim(self):
        later_operation = "44444444-4444-4444-8444-444444444444"
        later_execution = "55555555-5555-4555-8555-555555555555"
        later_claim = "66666666-6666-4666-8666-666666666666"
        later_digest = "d" * 64

        with self._connection() as conn:
            conn.execute(
                "UPDATE firewall_claim_outbox "
                "SET lease_expires_at = ? WHERE operation_id = ?",
                (self.now - 1, OPERATION_ID),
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

        self.assertEqual(result["expired"], 1)
        self.assertEqual(result["attempted"], 1)
        self.assertEqual(result["succeeded"], 1)
        inspect_mock.assert_called_once()
        self.assertEqual(
            inspect_mock.call_args.args[0]["operation_id"],
            later_operation,
        )

'''

marker = "    def _signed_response(self):\n"
assert source.count(old_helper) == 1, "worker helper occurrence mismatch"
assert source.count(marker) == 1, "signed response marker mismatch"
assert "test_expired_old_claim_does_not_starve_later_valid_claim" not in source

# Add a parameterized signed-response helper while preserving the original fixture.
signed_helper = '''    def _signed_response_for(self, operation_id, request_digest, claim_id):
        payload = {
            "operation_id": operation_id,
            "request_digest": request_digest,
            "claim_id": claim_id,
            "nonce": NONCE,
            "issued_at": self.now,
            "authorization": {
                "operation_id": operation_id,
                "request_digest": request_digest,
                "claim": {"claim_id": claim_id},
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

'''

# The worker must receive the second Claim's signed response.
# Reuse the existing response serializer by adding a generalized helper.
source = source.replace(old_helper, new_helper)
source = source.replace(marker, signed_helper + marker)
test_marker = "    def test_worker_persists_verified_evidence_and_succeeds_attempt(self):\n"
assert source.count(test_marker) == 1, "test insertion marker mismatch"
source = source.replace(test_marker, test_method + test_marker)

ast.parse(source)
backup = path.with_name(path.name + ".bak-starvation-test")
assert not backup.exists(), f"backup already exists: {backup}"
shutil.copy2(path, backup)
tmp = path.with_name(path.name + ".tmp")
tmp.write_text(source, encoding="utf-8")
ast.parse(tmp.read_text(encoding="utf-8"))
tmp.replace(path)
print("BACKUP_CREATED", backup.name)
print("STARVATION_TEST_ADDED")
print("AST_PARSE_PASS")
print("LINES", len(source.splitlines()))
PY
