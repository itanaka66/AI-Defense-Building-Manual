# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 2: Making Tests Use Explicit Settings
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("tests/test_firewall_inspect_evidence_store.py")
source = path.read_text()

old = '''    def test_explicit_verifier_config_saves_and_reverifies(self):
        self.conn.execute("BEGIN IMMEDIATE")
        row = store.save_verified_evidence(
            self.conn,
            operation_id=self.OPERATION_ID,
            request_digest=self.DIGEST,
            claim_id=self.CLAIM_ID,
            nonce=self.NONCE,
            raw_response=self.make_response(),
            verifier_config=self.verifier_config,
        )
        self.conn.commit()

        payload = store.verify_stored_evidence(
            self.conn,
            operation_id=self.OPERATION_ID,
            request_digest=self.DIGEST,
            claim_id=self.CLAIM_ID,
            now=self.NOW + 2,
            verifier_config=self.verifier_config,
        )
        self.assertEqual(row["key_id"], self.verifier_config.key_id)
        self.assertEqual(payload["nonce"], self.NONCE)
'''
new = '''    def test_explicit_verifier_config_saves_and_reverifies(self):
        self.conn.execute("BEGIN IMMEDIATE")
        with patch.object(
            verifier.settings,
            "firewall_evidence_public_key_file",
            "/nonexistent/production-verifier-key.pub",
        ):
            row = store.save_verified_evidence(
                self.conn,
                operation_id=self.OPERATION_ID,
                request_digest=self.DIGEST,
                claim_id=self.CLAIM_ID,
                nonce=self.NONCE,
                raw_response=self.make_response(),
                verifier_config=self.verifier_config,
            )
            self.conn.commit()

            payload = store.verify_stored_evidence(
                self.conn,
                operation_id=self.OPERATION_ID,
                request_digest=self.DIGEST,
                claim_id=self.CLAIM_ID,
                now=self.NOW + 2,
                verifier_config=self.verifier_config,
            )
        self.assertEqual(row["key_id"], self.verifier_config.key_id)
        self.assertEqual(payload["nonce"], self.NONCE)
'''
assert source.count(old) == 1
updated = source.replace(old, new, 1)
ast.parse(updated)

backup = path.with_name(path.name + ".bak-verifier-config-isolation")
if backup.exists():
    raise SystemExit(f"ABORT backup exists: {backup}")
shutil.copy2(path, backup)

fd, tmp = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
try:
    with os.fdopen(fd, "w") as f:
        f.write(updated)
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
print("VERIFIER_CONFIG_INDEPENDENCE_TEST_UPDATED")
print("AST_PARSE_PASS")
PY
