# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 79 — Chapter 2: Re-checking When Execution Starts
# Section: 2.2 Adding the Re-checks
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

python3 - <<'PY'
from pathlib import Path

source_path = Path("app/services/execution_gateway.py")
source = source_path.read_text()

old = '''        row = conn.execute(
            """
            SELECT executor_id, status
            FROM execution_records
            WHERE execution_id = ?
            """,
            (execution_id,),
        ).fetchone()

        if row is None:
            raise ExecutionIntegrityError("Execution record not found")
        if row["executor_id"] != executor_id:
            raise ExecutionIntegrityError("Executor identity mismatch")
        if row["status"] != "claimed":
            raise ExecutionConflictError("Execution is not in claimed state")
'''

new = '''        row = conn.execute(
            """
            SELECT
                e.executor_id, e.status, e.proposal_id,
                e.action_type, e.target_ip, e.ttl_seconds,
                p.status AS proposal_status,
                p.action_type AS proposal_action_type,
                p.target_ip AS proposal_target_ip,
                p.ttl_seconds AS proposal_ttl_seconds,
                p.requires_human_approval,
                a.decision
            FROM execution_records AS e
            JOIN action_proposals AS p ON p.proposal_id = e.proposal_id
            JOIN action_approvals AS a ON a.proposal_id = p.proposal_id
            WHERE e.execution_id = ?
            """,
            (execution_id,),
        ).fetchone()

        if row is None:
            raise ExecutionIntegrityError(
                "Execution, proposal, or approval record not found"
            )
        if row["executor_id"] != executor_id:
            raise ExecutionIntegrityError("Executor identity mismatch")
        if row["status"] != "claimed":
            raise ExecutionConflictError("Execution is not in claimed state")
        if row["proposal_status"] != "approved" or row["decision"] != "approved":
            raise ProposalNotApprovedError(
                "Proposal and approval must remain approved until execution starts"
            )
        if row["requires_human_approval"] != 1:
            raise ExecutionIntegrityError("Human approval is no longer enforced")
        if (
            row["action_type"] != row["proposal_action_type"]
            or row["target_ip"] != row["proposal_target_ip"]
            or row["ttl_seconds"] != row["proposal_ttl_seconds"]
        ):
            raise ExecutionIntegrityError(
                "Approved proposal details differ from the claimed execution"
            )

        _validate_action(row)
'''

if source.count(old) != 1:
    raise SystemExit("ABORT: start_execution block did not match exactly once")

test_path = Path("tests/test_execution_gateway.py")
tests = test_path.read_text()
marker = "    def test_cannot_finish_before_start(self):\n"

new_tests = '''    def test_start_rejects_proposal_that_is_no_longer_approved(self):
        self.add_proposal()
        claimed = self.claim()
        self.conn.execute(
            "UPDATE action_proposals SET status = 'rejected' WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        with self.assertRaises(ProposalNotApprovedError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

    def test_start_rejects_approval_that_is_no_longer_approved(self):
        self.add_proposal()
        claimed = self.claim()
        self.conn.execute(
            "UPDATE action_approvals SET decision = 'rejected' WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        with self.assertRaises(ProposalNotApprovedError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

    def test_start_rejects_changed_target_ip(self):
        self.add_proposal()
        claimed = self.claim()
        self.conn.execute(
            "UPDATE action_proposals SET target_ip = '1.1.1.1' WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        with self.assertRaises(ExecutionIntegrityError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

    def test_start_rejects_changed_ttl(self):
        self.add_proposal()
        claimed = self.claim()
        self.conn.execute(
            "UPDATE action_proposals SET ttl_seconds = 600 WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        with self.assertRaises(ExecutionIntegrityError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

    def test_start_rejects_changed_action_type(self):
        self.add_proposal()
        claimed = self.claim()
        self.conn.execute(
            "UPDATE action_proposals SET action_type = 'notify' WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        with self.assertRaises(ExecutionIntegrityError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

'''

if tests.count(marker) != 1:
    raise SystemExit("ABORT: test insertion point did not match exactly once")

source_path.write_text(source.replace(old, new, 1))
test_path.write_text(tests.replace(marker, new_tests + marker, 1))
print("SOURCE_CHANGE=APPLIED")
print("TEST_CHANGE=APPLIED")
PY

RESULT=$?
[ "$RESULT" -eq 0 ] || exit "$RESULT"

echo
echo "===== COMPILE CHECK ====="
venv/bin/python -m py_compile app/services/execution_gateway.py tests/test_execution_gateway.py
[ "$?" -eq 0 ] || exit 1

echo
echo "===== TARGETED TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest tests.test_execution_gateway -v
[ "$?" -eq 0 ] || exit 1

echo
echo "===== FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover -s tests -p 'test_*.py' -v
