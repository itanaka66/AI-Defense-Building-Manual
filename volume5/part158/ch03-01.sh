# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 158 — Chapter 3: Fixing the Tests
# Section: 3.1 The Table in the Integration Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import shutil

p = Path("tests/test_approval_integration.py")
backup = p.with_name(p.name + ".pre-approval-id-20261212")
shutil.copy2(p, backup)

s = p.read_text()
old_schema = """CREATE TABLE action_approvals (
                    proposal_id TEXT PRIMARY KEY,
                    decision TEXT NOT NULL,"""
new_schema = """CREATE TABLE action_approvals (
                    approval_id TEXT NOT NULL UNIQUE,
                    proposal_id TEXT PRIMARY KEY,
                    decision TEXT NOT NULL,"""
old_insert = """conn.execute(
                "INSERT INTO action_approvals "
                "(proposal_id, decision) VALUES (?, 'pending')",
                (self.proposal_id,),
            )"""
new_insert = """conn.execute(
                "INSERT INTO action_approvals "
                "(approval_id, proposal_id, decision) VALUES (?, ?, 'pending')",
                (str(uuid4()), self.proposal_id),
            )"""

if s.count(old_schema) != 1 or s.count(old_insert) != 1:
    raise SystemExit("PATCH_ABORTED: expected source pattern count mismatch")

s = s.replace(old_schema, new_schema).replace(old_insert, new_insert)
p.write_text(s)
print("INTEGRATION_TEST_SCHEMA_PATCHED")
print(f"BACKUP={backup}")
PY
