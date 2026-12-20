# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 195 — Chapter 3: Fixing the SQL Strings
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c '
import ast
import hashlib
from pathlib import Path

p = Path("app/services/firewall_claim_outbox.py")
backup = Path("app/services/firewall_claim_outbox.py.pre-sql-literals-20261216")
expected = "f442963503ce1c6389b90545cf24e2bad34100979c537f7d64ab23b229f7d58e"
if not backup.is_file() or hashlib.sha256(backup.read_bytes()).hexdigest() != expected:
    raise SystemExit("ABORT: backup verification failed")
src = p.read_text()
if hashlib.sha256(src.encode()).hexdigest() != expected:
    raise SystemExit("ABORT: source changed unexpectedly")
q = chr(39)
replacements = [
    ("VALUES (?, ?, ?, pending, ?)", "VALUES (?, ?, ?, " + q + "pending" + q + ", ?)", 1),
    ("WHERE status = pending ", "WHERE status = " + q + "pending" + q + " ", 1),
    ("WHERE status = unknown ", "WHERE status = " + q + "unknown" + q + " ", 1),
    ("SET status = unknown, attempted_at", "SET status = " + q + "unknown" + q + ", attempted_at", 1),
    ("AND status = pending", "AND status = " + q + "pending" + q, 1),
    ("SET status = recovery_required, ", "SET status = " + q + "recovery_required" + q + ", ", 2),
    ("recovery_reason = claim_lease_expired_before_confirmation ", "recovery_reason = " + q + "claim_lease_expired_before_confirmation" + q + " ", 1),
    ("AND claim_id = ? AND status = unknown", "AND claim_id = ? AND status = " + q + "unknown" + q, 2),
    ("SET status = claimed, claimed_at", "SET status = " + q + "claimed" + q + ", claimed_at", 1),
    ("AND status IN (pending, unknown)", "AND status IN (" + q + "pending" + q + ", " + q + "unknown" + q + ")", 1),
]
for old, new, expected_count in replacements:
    count = src.count(old)
    if count != expected_count:
        raise SystemExit("ABORT: occurrence mismatch: " + old + " count=" + str(count))
    src = src.replace(old, new)
ast.parse(src)
tmp = p.with_suffix(".py.tmp")
tmp.write_text(src)
ast.parse(tmp.read_text())
tmp.replace(p)
print("SOURCE_PATCH_OK")
print("backup_sha256:", hashlib.sha256(backup.read_bytes()).hexdigest())
print("source_sha256:", hashlib.sha256(p.read_bytes()).hexdigest())
print("source_changed:", hashlib.sha256(p.read_bytes()).hexdigest() != expected)
'
