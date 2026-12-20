# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 200 — Chapter 1: Adding Executor Errors
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 -c '
import ast
import pathlib
import shutil
import os
p = pathlib.Path("/usr/local/libexec/firewall-executor")
s = p.read_text()
old = """                "execution_claim_conflict",
                "recovery_required",
                "claim_schema_missing",
"""
new = """                "execution_claim_conflict",
                "execution_claim_schema_invalid",
                "execution_claim_integrity_error",
                "recovery_required",
                "claim_schema_missing",
"""
if s.count(old) != 1:
    raise SystemExit("EXPECTED_BLOCK_COUNT_MISMATCH")
candidate = s.replace(old, new, 1)
ast.parse(candidate)
backup = p.with_name(p.name + ".pre-claim-error-codes")
if backup.exists():
    raise SystemExit("BACKUP_ALREADY_EXISTS")
shutil.copy2(p, backup)
tmp = p.with_name(p.name + ".claim-error-codes.tmp")
tmp.write_text(candidate)
os.chown(tmp, p.stat().st_uid, p.stat().st_gid)
os.chmod(tmp, p.stat().st_mode & 0o7777)
os.replace(tmp, p)
ast.parse(p.read_text())
print("SOURCE_UPDATE_PASS")
print("AST_PARSE_PASS")
print("BACKUP", backup)
'
