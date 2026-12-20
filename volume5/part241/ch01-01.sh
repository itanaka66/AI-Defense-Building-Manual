# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 241 — Chapter 1: Aligning the Evidence Format
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 - <<'PY'
import ast
import os
import tempfile
import shutil
from pathlib import Path

path = Path("/usr/local/libexec/firewall-executor-test/firewall-executor-test")
source = path.read_text()
old = '''        payload = {
            "operation_id": request["operation_id"],
            "request_digest": request["request_digest"],
            "claim_id": request["claim_id"],
            "nonce": request["nonce"],
            "issued_at": int(__import__("time").time()),
            "authorization": record,
            **inspection_state,
            "firewall_state": "installed" if snapshot["installed"] else "set_absent",
            "set_membership": snapshot["membership"],
            "candidate_drop_rule": snapshot["rule_present"],
            "effective_blocked": None,
            "remaining_seconds": snapshot["remaining_seconds"],
            "snapshot_id": snapshot["snapshot_id"],
            "captured_at": snapshot["captured_at"],
            "raw_sha256": snapshot["raw_sha256"],
            "rule_handle": snapshot["rule_handle"],
            "rule_ruleset_array_position": snapshot["rule_ruleset_array_position"],
            "established_ruleset_array_position": snapshot["established_ruleset_array_position"],
            "mutated": False,
        }
'''
new = '''        active_membership = (
            snapshot["remaining_seconds"] is not None
            and snapshot["remaining_seconds"] > 0
        )
        snapshot_evidence = {
            "installed": snapshot["installed"],
            "set_present": snapshot["set_present"],
            "rule_present": snapshot["rule_present"],
            "membership": active_membership,
            "remaining_seconds": snapshot["remaining_seconds"],
            "effective_blocked": None,
            "mutated": False,
        }
        payload = {
            "operation_id": request["operation_id"],
            "request_digest": request["request_digest"],
            "claim_id": request["claim_id"],
            "nonce": request["nonce"],
            "issued_at": int(__import__("time").time()),
            "authorization": record,
            **inspection_state,
            "firewall_state": "set_present" if snapshot["set_present"] else "set_absent",
            "set_membership": active_membership if snapshot["set_present"] else False,
            "candidate_drop_rule": snapshot["rule_present"] if snapshot["set_present"] else None,
            "effective_blocked": None,
            **({"remaining_seconds": snapshot["remaining_seconds"]} if snapshot["set_present"] else {}),
            "snapshot": snapshot_evidence,
            "snapshot_id": snapshot["snapshot_id"],
            "captured_at": snapshot["captured_at"],
            "raw_sha256": snapshot["raw_sha256"],
            "rule_handle": snapshot["rule_handle"],
            "rule_ruleset_array_position": snapshot["rule_ruleset_array_position"],
            "established_ruleset_array_position": snapshot["established_ruleset_array_position"],
            "mutated": False,
        }
'''
count = source.count(old)
if count != 1:
    raise SystemExit(f"PATCH_ABORT: expected exactly 1 target block, found {count}")

updated = source.replace(old, new, 1)
ast.parse(updated, filename=str(path))

backup = path.with_name(path.name + ".pre-inspect-payload-compat")
if backup.exists():
    raise SystemExit(f"PATCH_ABORT: backup already exists: {backup}")
shutil.copy2(path, backup)

fd, temp_name = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
try:
    with os.fdopen(fd, "w") as stream:
        stream.write(updated)
        stream.flush()
        os.fsync(stream.fileno())
    os.chmod(temp_name, path.stat().st_mode)
    os.chown(temp_name, path.stat().st_uid, path.stat().st_gid)
    os.replace(temp_name, path)
except Exception:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise

print("PATCH_APPLIED")
print("AST_PARSE_PASS")
print(f"BACKUP={backup}")
print(f"UPDATED_BYTES={path.stat().st_size}")
PY
