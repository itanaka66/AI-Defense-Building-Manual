# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 195 — Chapter 3: Fixing the SQL Strings
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c '
import ast
import hashlib
import shutil
from pathlib import Path

p = Path("app/services/firewall_claim_outbox.py")
backup = Path("app/services/firewall_claim_outbox.py.pre-sql-literals-20261216")
if backup.exists():
    raise SystemExit("ABORT: backup already exists")

src = p.read_text()
replacements = [
    ("VALUES (?, ?, ?, pending, ?)", "VALUES (?, ?, ?, 'pending', ?)", 1),
    ("WHERE status = pending ", "WHERE status = 'pending' ", 1),
    ("WHERE status = unknown ", "WHERE status = 'unknown' ", 1),
    ("SET status = unknown, attempted_at", "SET status = 'unknown', attempted_at", 1),
    ("AND status = pending", "AND status = 'pending'", 1),
    ("SET status = recovery_required, ", "SET status = 'recovery_required', ", 2),
    ("recovery_reason = claim_lease_expired_before_confirmation ", "recovery_reason = 'claim_lease_expired_before_confirmation' ", 1),
    ("AND claim_id = ? AND status = unknown", "AND claim_id = ? AND status = 'unknown'", 2),
    ("SET status = claimed, claimed_at", "SET status = 'claimed', claimed_at", 1),
    ("AND status IN (pending, unknown)", "AND status IN ('pending', 'unknown')", 1),
]
for old, new, expected in replacements:
    count = src.count(old)
    if count != expected:
        raise SystemExit("ABORT: expected " + str(expected) + ", found " + str(count) + " for " + old)
    src = src.replace(old, new)

ast.parse(src)
shutil.copy2(p, backup)
tmp = p.with_suffix(".py.tmp")
tmp.write_text(src)
ast.parse(tmp.read_text())
tmp.replace(p)
print("SOURCE_PATCH_OK")
print("backup_sha256:", hashlib.sha256(backup.read_bytes()).hexdigest())
print("source_sha256:", hashlib.sha256(p.read_bytes()).hexdigest())
print("syntax: PASS")
'
