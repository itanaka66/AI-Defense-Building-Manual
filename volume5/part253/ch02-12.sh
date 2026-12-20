# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 2: Making Tests Use Explicit Settings
# Run on: VM 230
# Script 12 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("tests/test_firewall_inspect_worker.py")
source = path.read_text()

old = '''    def _run_worker(self, inspect_mock, save_mock=None, limit=10):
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
new = '''    def _run_worker(
        self,
        inspect_mock,
        save_mock=None,
        limit=10,
        verifier_config=None,
    ):
        with (
            patch.object(transport, "_db_connection", self._connection),
            patch.object(transport.time, "time", return_value=self.now),
            patch.object(transport, "inspect_claim_record", inspect_mock),
        ):
            if save_mock is None:
                return transport.inspect_claimed_without_evidence(
                    limit=limit,
                    db_path=self.db_path,
                    verifier_config=verifier_config,
                )
            with patch.object(transport, "save_verified_evidence", save_mock):
                return transport.inspect_claimed_without_evidence(
                    limit=limit,
                    db_path=self.db_path,
                    verifier_config=verifier_config,
                )
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

old = '''    def test_inspect_failure_marks_attempt_failed_without_evidence(self):
'''
new = '''    def test_worker_uses_explicit_verifier_config_independent_of_global_path(self):
        config = verifier.InspectEvidenceVerifierConfig(
            key_id=verifier.EXPECTED_KEY_ID,
            public_key_path=str(self.key_path),
        )
        inspect_mock = Mock(
            return_value={
                "raw_response": self._signed_response(),
                "verified_payload": {},
                "nonce": NONCE,
            }
        )

        with patch.object(
            verifier.settings,
            "firewall_evidence_public_key_file",
            "/nonexistent/production-verifier-key.pub",
        ):
            result = self._run_worker(
                inspect_mock,
                verifier_config=config,
            )
            with self._connection() as conn:
                verified = evidence_store.verify_stored_evidence(
                    conn,
                    operation_id=OPERATION_ID,
                    request_digest=DIGEST,
                    claim_id=CLAIM_ID,
                    now=self.now,
                    verifier_config=config,
                )

        self.assertEqual(result["succeeded"], 1)
        self.assertIs(
            inspect_mock.call_args.kwargs["verifier_config"],
            config,
        )
        self.assertEqual(verified["nonce"], NONCE)

    def test_inspect_failure_marks_attempt_failed_without_evidence(self):
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

ast.parse(source)
backup = path.with_name(path.name + ".bak-explicit-verifier-config")
if backup.exists():
    raise SystemExit(f"ABORT backup exists: {backup}")
shutil.copy2(path, backup)

fd, tmp = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
try:
    with os.fdopen(fd, "w") as f:
        f.write(source)
        f.flush()
        os.fsync(f.fileno())
    os.replace(tmp, path)
except Exception:
    try:
        os.unlink(tmp)
    except FileNotFoundError:
        pass
    raise

print(f"BACKUP_CREATED {backup}")
print("WORKER_EXPLICIT_VERIFIER_TEST_ADDED")
print("AST_PARSE_PASS")
PY
