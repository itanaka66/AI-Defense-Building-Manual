# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 3: Checking the Principal ID at claim, start and finish
# Section: 3.3 Checking It at start and finish
# Run on: VM 230
# Script 5 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_execution_gateway.py
# Purpose: add principal mismatch tests for start and finish
# Changes: shadow tests only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
text = path.read_text()

anchor = '''    def test_claim_requires_both_records_approved(self):
'''

addition = '''    def test_start_rejects_different_executor_principal(self):
        self.add_proposal()
        claimed = claim_execution(
            self.conn,
            self.proposal_id,
            "shared-executor-label",
            executor_principal_id="principal-owner",
        )
        with self.assertRaises(ExecutionIntegrityError):
            start_execution(
                self.conn,
                claimed["execution_id"],
                "shared-executor-label",
                executor_principal_id="principal-attacker",
            )
        status = self.conn.execute(
            "SELECT status FROM execution_records WHERE execution_id = ?",
            (claimed["execution_id"],),
        ).fetchone()["status"]
        self.assertEqual(status, "claimed")

    def test_finish_rejects_different_executor_principal(self):
        self.add_proposal()
        claimed = claim_execution(
            self.conn,
            self.proposal_id,
            "shared-executor-label",
            executor_principal_id="principal-owner",
        )
        start_execution(
            self.conn,
            claimed["execution_id"],
            "shared-executor-label",
            executor_principal_id="principal-owner",
        )
        with self.assertRaises(ExecutionIntegrityError):
            finish_execution(
                self.conn,
                claimed["execution_id"],
                "shared-executor-label",
                True,
                executor_principal_id="principal-attacker",
            )
        status = self.conn.execute(
            "SELECT status FROM execution_records WHERE execution_id = ?",
            (claimed["execution_id"],),
        ).fetchone()["status"]
        self.assertEqual(status, "executing")

'''

if text.count(anchor) != 1:
    raise SystemExit("TEST_INSERTION_ANCHOR_NOT_UNIQUE")
if "test_start_rejects_different_executor_principal" in text:
    raise SystemExit("TESTS_ALREADY_EXIST")

path.write_text(text.replace(anchor, addition + anchor, 1))
print("START_FINISH_PRINCIPAL_TESTS_ADDED")
PY
