# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 4: Separating the Approver from the Executor
# Section: 4.2 Adjusting the Tests
# Run on: VM 230
# Script 8 of chapter 4 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-manager/tests/test_execution_authorization_claim.py")
s = p.read_text()

anchor = '''    def test_missing_approval_audit_rolls_back_claim(self):
'''
test = '''    def test_same_approver_and_executor_principal_is_rejected(self):
        self.add_approval_audit()
        self.conn.execute(
            """
            UPDATE audit_logs
            SET actor_principal_id = 'principal-test'
            WHERE action = 'action_approved' AND target_id = ?
            """,
            (self.proposal_id,),
        )
        self.conn.commit()

        with self.assertRaises(ExecutionIntegrityError):
            self.claim()

        self.assertEqual(self.execution_count(), 0)

'''
if s.count(anchor) != 1:
    raise SystemExit("Expected exactly one test insertion point")

p.write_text(s.replace(anchor, test + anchor, 1))
print("Added same-principal rejection test")
PY
