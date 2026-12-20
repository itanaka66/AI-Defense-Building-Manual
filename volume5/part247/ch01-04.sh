# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 247 — Chapter 1: Adding the Evidence Check
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager && /usr/bin/python3 - <<'PY'
import ast
import os
import shutil
import tempfile
from pathlib import Path

path = Path("tests/test_firewall_execution_claim_gate.py")
source = path.read_text(encoding="utf-8")

replacements = [
(
    "import json\nimport sqlite3\n",
    "import base64\nimport json\nimport secrets\nimport sqlite3\n",
),
(
    "from unittest.mock import patch\n",
    "from unittest.mock import patch\n\n"
    "from cryptography.hazmat.primitives import serialization\n"
    "from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey\n",
),
(
    "from app.services import firewall_inspect_evidence_store as inspect_store\n",
    "from app.services import firewall_inspect_evidence_store as inspect_store\n"
    "from app.services import firewall_inspect_evidence as inspect_verifier\n",
),
(
    "        self.db_path = Path(self.tempdir.name) / \"gate.db\"\n",
    "        self.db_path = Path(self.tempdir.name) / \"gate.db\"\n"
    "        self.evidence_key = Ed25519PrivateKey.generate()\n"
    "        self.evidence_public_path = Path(self.tempdir.name) / \"evidence.pub\"\n"
    "        self.evidence_public_path.write_bytes(\n"
    "            self.evidence_key.public_key().public_bytes(\n"
    "                serialization.Encoding.PEM,\n"
    "                serialization.PublicFormat.SubjectPublicKeyInfo,\n"
    "            )\n"
    "        )\n"
    "        self.evidence_public_path.chmod(0o644)\n"
    "        self.evidence_key_patch = patch.object(\n"
    "            inspect_verifier.settings,\n"
    "            \"firewall_evidence_public_key_file\",\n"
    "            str(self.evidence_public_path),\n"
    "        )\n"
    "        self.evidence_key_patch.start()\n",
),
(
    "    def tearDown(self):\n        self.tempdir.cleanup()\n",
    "    def tearDown(self):\n"
    "        self.evidence_key_patch.stop()\n"
    "        self.tempdir.cleanup()\n",
),
]

updated = source
for old, new in replacements:
    if updated.count(old) != 1:
        raise SystemExit("PATCH_ABORT: anchor count mismatch: " + repr(old[:80]))
    updated = updated.replace(old, new)

helper_anchor = '''    def _assert_still_claimed(self):
        conn = sqlite3.connect(self.db_path)
        try:
            status = conn.execute(
                "SELECT status FROM execution_records WHERE execution_id = ?",
                (self.execution_id,),
            ).fetchone()[0]
            self.assertEqual(status, "claimed")
        finally:
            conn.close()

'''
helper = helper_anchor + '''    def _save_actionable_inspect_evidence(self):
        now = int(time.time())
        nonce = secrets.token_hex(32)
        payload = {
            "operation_id": self.execution_id,
            "request_digest": self.digest,
            "claim_id": self.claim_id,
            "nonce": nonce,
            "issued_at": now,
            "authorization": {
                "operation_id": self.execution_id,
                "request_digest": self.digest,
                "claim": {"claim_id": self.claim_id},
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
        signature = self.evidence_key.sign(
            inspect_verifier.DOMAIN + canonical
        )
        raw = json.dumps(
            {
                "ok": True,
                "action": "inspect",
                "evidence": {
                    "protocol": inspect_verifier.PROTOCOL,
                    "key_id": inspect_verifier.EXPECTED_KEY_ID,
                    "payload": payload,
                    "signature": base64.b64encode(signature).decode("ascii"),
                },
                "mutated": False,
            },
            sort_keys=True,
            separators=(",", ":"),
        ).encode("utf-8")

        conn = sqlite3.connect(self.db_path)
        conn.row_factory = sqlite3.Row
        try:
            conn.execute("PRAGMA foreign_keys = ON")
            conn.execute("BEGIN IMMEDIATE")
            inspect_store.save_verified_evidence(
                conn,
                operation_id=self.execution_id,
                request_digest=self.digest,
                claim_id=self.claim_id,
                nonce=nonce,
                raw_response=raw,
                verified_at=now,
            )
            conn.commit()
        except Exception:
            conn.rollback()
            raise
        finally:
            conn.close()

'''
if updated.count(helper_anchor) != 1:
    raise SystemExit("PATCH_ABORT: helper insertion anchor mismatch")
updated = updated.replace(helper_anchor, helper)

test_anchor = '''    def test_valid_claim_without_inspect_evidence_is_rejected(self):
        self._mark_valid_claim()
        with self.assertRaises(ExecutionIntegrityError):
            self._start()
        self._assert_still_claimed()

'''
new_test = test_anchor + '''    def test_valid_signed_inspect_evidence_starts_execution(self):
        self._mark_valid_claim()
        self._save_actionable_inspect_evidence()
        result = self._start()
        self.assertEqual(result["status"], "executing")

'''
if updated.count(test_anchor) != 1:
    raise SystemExit("PATCH_ABORT: test insertion anchor mismatch")
updated = updated.replace(test_anchor, new_test)

ast.parse(updated)
backup = path.with_name(path.name + ".bak-inspect-evidence-signed-test")
if backup.exists():
    raise SystemExit("PATCH_ABORT: backup already exists")
shutil.copy2(path, backup)

fd, temp_name = tempfile.mkstemp(
    prefix=".firewall_execution_claim_gate.",
    suffix=".tmp",
    dir=str(path.parent),
)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(updated)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temp_name, path)
except Exception:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise

print("BACKUP_CREATED", backup)
print("AST_PARSE_PASS")
print("SIGNED_EVIDENCE_HELPER_ADDED")
print("POSITIVE_GATE_TEST_ADDED")
print("LINES", len(updated.splitlines()))
PY
