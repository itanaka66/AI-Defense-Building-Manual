# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 246 — Chapter 3: Rechecking State When Reading
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
import os
import shutil
import tempfile
from pathlib import Path

path = Path("app/services/firewall_inspect_evidence_store.py")
source = path.read_text(encoding="utf-8")

old = '''    if type(current) is not int:
        raise FirewallInspectEvidenceStoreError(
            "Invalid evidence verification time"
        )

    try:
        payload = verifier.verify_inspect_json(
'''

new = '''    if type(current) is not int or current <= 0:
        raise FirewallInspectEvidenceStoreError(
            "Invalid evidence verification time"
        )

    claim = conn.execute(
        """
        SELECT request_digest, claim_id, status, claimed_at, lease_expires_at
        FROM firewall_claim_outbox
        WHERE operation_id = ?
        """,
        (operation_id,),
    ).fetchone()

    if (
        claim is None
        or claim["request_digest"] != request_digest
        or claim["claim_id"] != claim_id
        or claim["status"] != "claimed"
        or type(claim["claimed_at"]) is not int
        or type(claim["lease_expires_at"]) is not int
        or not (claim["claimed_at"] <= current < claim["lease_expires_at"])
    ):
        raise FirewallInspectEvidenceStoreError(
            "Claim is not currently valid for Inspect Evidence"
        )

    authorization = conn.execute(
        """
        SELECT request_digest, status
        FROM firewall_authorization_outbox
        WHERE operation_id = ?
        """,
        (operation_id,),
    ).fetchone()

    if (
        authorization is None
        or authorization["request_digest"] != request_digest
        or authorization["status"] != "registered"
    ):
        raise FirewallInspectEvidenceStoreError(
            "Authorization is not registered for Inspect Evidence"
        )

    try:
        payload = verifier.verify_inspect_json(
'''

count = source.count(old)
if count != 1:
    raise SystemExit(f"PATCH_ABORT: expected one target, found {count}")

updated = source.replace(old, new, 1)
ast.parse(updated, filename=str(path))
compile(updated, str(path), "exec")

backup = path.with_name(path.name + ".bak-live-claim-check")
if backup.exists():
    raise SystemExit(f"PATCH_ABORT: backup already exists: {backup}")
shutil.copy2(path, backup)

fd, temporary = tempfile.mkstemp(
    prefix=path.name + ".",
    suffix=".tmp",
    dir=str(path.parent),
)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(updated)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temporary, path)
except BaseException:
    try:
        os.unlink(temporary)
    except FileNotFoundError:
        pass
    raise

print("PATCH_APPLIED")
print("BACKUP", backup)
print("AST_PARSE_PASS")
print("COMPILE_PASS")
PY
