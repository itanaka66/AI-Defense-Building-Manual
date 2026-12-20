# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 107 — Chapter 1: Cancellation
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_execution_gateway.py
# Purpose: test rejection of cancellation requests and confirmations due to principal mismatch
# Changes: shadow test code only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
text = path.read_text()

marker = "\n\nclass TestExecutionCancellation"
if text.count(marker) != 1:
    raise SystemExit("CANCELLATION_TEST_CLASS_MARKER_NOT_UNIQUE")

tests = '''

    def test_cancel_request_rejects_different_executor_principal(self):
        self.add_proposal()
        claimed = claim_execution(
            self.conn,
            self.proposal_id,
            "shared-executor-label",
            executor_principal_id="principal-owner",
        )

        with self.assertRaises(ExecutionIntegrityError):
            request_execution_cancel(
                self.conn,
                claimed["execution_id"],
                "shared-executor-label",
                executor_principal_id="principal-attacker",
            )

        row = self.conn.execute(
            "SELECT status FROM execution_records WHERE execution_id = ?",
            (claimed["execution_id"],),
        ).fetchone()
        self.assertEqual(row["status"], "claimed")

    def test_cancel_confirmation_rejects_different_executor_principal(self):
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
        request_execution_cancel(
            self.conn,
            claimed["execution_id"],
            "shared-executor-label",
            executor_principal_id="principal-owner",
        )

        with self.assertRaises(ExecutionIntegrityError):
            confirm_execution_cancel(
                self.conn,
                claimed["execution_id"],
                "shared-executor-label",
                executor_principal_id="principal-attacker",
            )

        row = self.conn.execute(
            "SELECT status FROM execution_records WHERE execution_id = ?",
            (claimed["execution_id"],),
        ).fetchone()
        self.assertEqual(row["status"], "cancel_requested")
'''

# To add the test methods just before a class declaration,
# insert them into the cancellation test class, not at the end of the preceding class.
class_start = text.index(marker) + 2
next_class = text.find("\n\nclass ", class_start + 1)
if next_class < 0:
    next_class = len(text)

section = text[class_start:next_class]
if "test_cancel_request_rejects_different_executor_principal" in section:
    raise SystemExit("CANCEL_PRINCIPAL_TESTS_ALREADY_PRESENT")

# Insert before the first method in the cancellation test class
method_pos = section.find("\n    def ")
if method_pos < 0:
    raise SystemExit("CANCELLATION_TEST_METHOD_NOT_FOUND")

section = section[:method_pos] + tests + section[method_pos:]
text = text[:class_start] + section + text[next_class:]

path.write_text(text)
print("CANCEL_PRINCIPAL_TESTS_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  tests/test_execution_gateway.py
