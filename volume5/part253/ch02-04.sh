# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 2: Making Tests Use Explicit Settings
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("tests/test_firewall_inspect_evidence_store.py")
source = path.read_text()

old = '''        self.key_patch = patch.object(
            verifier.settings,
            "firewall_evidence_public_key_file",
            str(self.key_path),
        )
        self.key_patch.start()
'''
new = '''        self.verifier_config = verifier.InspectEvidenceVerifierConfig(
            key_id=verifier.EXPECTED_KEY_ID,
            public_key_path=str(self.key_path),
        )
        self.key_patch = patch.object(
            verifier.settings,
            "firewall_evidence_public_key_file",
            str(self.key_path),
        )
        self.key_patch.start()
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

old = '''    def test_rejects_save_after_claim_lease_expiry(self):
'''
new = '''    def test_explicit_verifier_config_saves_and_reverifies(self):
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

    def test_rejects_save_after_claim_lease_expiry(self):
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

ast.parse(source)
backup = path.with_name(path.name + ".bak-explicit-verifier-test")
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
print("EXPLICIT_VERIFIER_STORE_TEST_ADDED")
print("AST_PARSE_PASS")
PY
