# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 200 — Chapter 1: Adding Executor Errors
# Run on: LXC401
# Script 2 of chapter 1 in this part

python3 -c '
import ast
import hashlib
import pathlib
import os
p = pathlib.Path("/usr/local/libexec/firewall-executor")
b = pathlib.Path("/usr/local/libexec/firewall-executor.pre-claim-error-codes")
s = p.read_text()
old = b.read_text()
ast.parse(s)
assert s.count("\"execution_claim_schema_invalid\"") == old.count("\"execution_claim_schema_invalid\"") + 1
assert s.count("\"execution_claim_integrity_error\"") == old.count("\"execution_claim_integrity_error\"") + 1
assert s.count("\"execution_claim_schema_invalid\"") == 1
assert s.count("\"execution_claim_integrity_error\"") == 1
assert p.stat().st_uid == b.stat().st_uid
assert p.stat().st_gid == b.stat().st_gid
assert (p.stat().st_mode & 0o7777) == (b.stat().st_mode & 0o7777)
print("ERROR_CODE_ALLOWLIST_PASS")
print("AST_PARSE_PASS")
print("OWNER_MODE_PASS")
print("SOURCE_SHA256", hashlib.sha256(p.read_bytes()).hexdigest())
print("BACKUP_SHA256", hashlib.sha256(b.read_bytes()).hexdigest())
'
