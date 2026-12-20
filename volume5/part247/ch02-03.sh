# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 247 — Chapter 2: Effects on Other Actions
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && /usr/bin/python3 - <<'PY'
import ast
import os
import shutil
import tempfile
from pathlib import Path

path = Path("tests/test_firewall_claim_gate_e2e.py")
source = path.read_text(encoding="utf-8")

replacements = [
    (
        "import sqlite3\nimport tempfile\n",
        "import sqlite3\nimport tempfile\nimport secrets\n",
    ),
    (
        "from unittest.mock import patch\n",
        "from unittest.mock import patch\n\nfrom cryptography.hazmat.primitives import serialization\nfrom cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey\n",
    ),
    (
        "from app.services import firewall_claim_transport as claim_transport\n",
        "from app.services import firewall_claim_transport as claim_transport\nfrom app.services import firewall_inspect_evidence as inspect_verifier\nfrom app.services import firewall_inspect_evidence_store as inspect_store\n",
    ),
    (
        "            proposal_id = str(uuid4())\n\n            conn = sqlite3.connect(db_path)\n",
        """            proposal_id = str(uuid4())

            evidence_key = Ed25519PrivateKey.generate()
            public_key_path = Path(directory) / "evidence.pub"
            public_key_path.write_bytes(
                evidence_key.public_key().public_bytes(
                    serialization.Encoding.PEM,
                    serialization.PublicFormat.SubjectPublicKeyInfo,
                )
            )
            public_key_path.chmod(0o644)
            key_patch = patch.object(
                inspect_verifier.settings,
                "firewall_evidence_public_key_file",
                str(public_key_path),
            )
            key_patch.start()
            self.addCleanup(key_patch.stop)

            conn = sqlite3.connect(db_path)
""",
    ),
    (
        "                initialize_authorization_schema(conn)\n                initialize_claim_schema(conn)\n",
        "                initialize_authorization_schema(conn)\n                initialize_claim_schema(conn)\n                inspect_store.initialize_schema(conn)\n",
    ),
    (
        """                started = start_execution_from_database(
                    execution_id, "claim-gate-e2e-executor"
                )
""",
        """                conn = sqlite3.connect(db_path)
                conn.row_factory = sqlite3.Row
                claim_row = conn.execute(
                    "SELECT claim_id, status, claimed_at, lease_expires_at "
                    "FROM firewall_claim_outbox WHERE operation_id = ?",
                    (execution_id,),
                ).fetchone()
                conn.close()
                self.assertIsNotNone(claim_row)
                self.assertEqual(claim_row["status"], "claimed")

                evidence_now = int(time.time())
                nonce = secrets.token_hex(32)
                evidence_payload = {
                    "operation_id": execution_id,
                    "request_digest": digest,
                    "claim_id": claim_row["claim_id"],
                    "nonce": nonce,
                    "issued_at": evidence_now,
                    "authorization": {
                        "operation_id": execution_id,
                        "request_digest": digest,
                        "claim": {"claim_id": claim_row["claim_id"]},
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
                    evidence_payload,
                    sort_keys=True,
                    separators=(",", ":"),
                    ensure_ascii=False,
                    allow_nan=False,
                ).encode("utf-8")
                signature = evidence_key.sign(
                    inspect_verifier.DOMAIN + canonical
                )
                raw_evidence = json.dumps(
                    {
                        "ok": True,
                        "action": "inspect",
                        "evidence": {
                            "protocol": inspect_verifier.PROTOCOL,
                            "key_id": inspect_verifier.EXPECTED_KEY_ID,
                            "payload": evidence_payload,
                            "signature": base64.b64encode(signature).decode("ascii"),
                        },
                        "mutated": False,
                    },
                    sort_keys=True,
                    separators=(",", ":"),
                ).encode("utf-8")

                conn = sqlite3.connect(db_path)
                conn.row_factory = sqlite3.Row
                try:
                    conn.execute("PRAGMA foreign_keys = ON")
                    conn.execute("BEGIN IMMEDIATE")
                    inspect_store.save_verified_evidence(
                        conn,
                        operation_id=execution_id,
                        request_digest=digest,
                        claim_id=claim_row["claim_id"],
                        nonce=nonce,
                        raw_response=raw_evidence,
                        verified_at=evidence_now,
                    )
                    conn.commit()
                except Exception:
                    conn.rollback()
                    raise
                finally:
                    conn.close()

                started = start_execution_from_database(
                    execution_id, "claim-gate-e2e-executor"
                )
""",
    ),
]

updated = source
for old, new in replacements:
    count = updated.count(old)
    if count != 1:
        raise SystemExit(
            f"PATCH_ABORT: expected one anchor, found {count}: {old[:90]!r}"
        )
    updated = updated.replace(old, new)

ast.parse(updated)
backup = path.with_name(path.name + ".bak-inspect-evidence-e2e")
if backup.exists():
    raise SystemExit(f"PATCH_ABORT: backup already exists: {backup}")
shutil.copy2(path, backup)

fd, temp_name = tempfile.mkstemp(
    prefix=".firewall_claim_gate_e2e.",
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
print("SIGNED_INSPECT_EVIDENCE_E2E_ADDED")
PY
