# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 2: Recording the Principal ID in the Recovery Audit Log
# Section: 2.3 Tests for the Recovery API
# Run on: VM 230
# Script 7 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: update the recovery API test for recording the audit principal
# Changes: only the shadow's tests/test_recovery_api.py

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path
p = Path("/var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py")
s = p.read_text()
old_ddl = """                target_id TEXT NOT NULL,
                reason TEXT
            );"""
new_ddl = """                target_id TEXT NOT NULL,
                reason TEXT,
                actor_principal_id TEXT
            );"""
old_select = """                SELECT actor, action, target_id, reason
                FROM audit_logs"""
new_select = """                SELECT actor, action, target_id, reason,
                       actor_principal_id
                FROM audit_logs"""
old_assert = """        self.assertEqual(row[3], "Independent recovery review completed")"""
new_assert = """        self.assertEqual(row[3], "Independent recovery review completed")
        self.assertEqual(row[4], "independent-recovery-principal")"""
for old, new, label in (
    (old_ddl, new_ddl, "audit_logs DDL"),
    (old_select, new_select, "audit_logs SELECT"),
    (old_assert, new_assert, "principal assertion"),
):
    count = s.count(old)
    if count != 1:
        raise SystemExit(f"{label}: expected 1 match, found {count}; no changes written")
    s = s.replace(old, new, 1)
p.write_text(s)
print("Recovery API audit principal test update: succeeded")
'
