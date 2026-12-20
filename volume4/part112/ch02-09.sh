# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 112 — Chapter 2: Integration Tests
# Section: 2.3 Error Cases
# Run on: VM 230
# Script 9 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify unapproved, pending and duplicate claim for the shadow execution API
# Changes: shadow tests/test_execution_api.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat >> tests/test_execution_api.py <<'PY'

    def test_claim_rejects_unapproved_proposal_with_409(self):
        conn = sqlite3.connect(self.db_path)
        try:
            conn.execute(
                "UPDATE action_proposals SET status = 'pending' "
                "WHERE proposal_id = ?",
                (self.proposal_id,),
            )
            conn.commit()
        finally:
            conn.close()

        response = self.claim()
        self.assertEqual(response.status_code, 409, response.text)

    def test_claim_rejects_pending_approval_with_409(self):
        conn = sqlite3.connect(self.db_path)
        try:
            conn.execute(
                "UPDATE action_approvals SET decision = 'pending' "
                "WHERE proposal_id = ?",
                (self.proposal_id,),
            )
            conn.commit()
        finally:
            conn.close()

        response = self.claim()
        self.assertEqual(response.status_code, 409, response.text)

    def test_duplicate_claim_returns_409(self):
        first = self.claim()
        self.assertEqual(first.status_code, 200, first.text)

        second = self.claim()
        self.assertEqual(second.status_code, 409, second.text)

        conn = sqlite3.connect(self.db_path)
        try:
            count = conn.execute(
                "SELECT COUNT(*) FROM execution_records WHERE proposal_id = ?",
                (self.proposal_id,),
            ).fetchone()[0]
        finally:
            conn.close()

        self.assertEqual(count, 1)
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  tests/test_execution_api.py \
  && echo "ERROR_CASE_TESTS_COMPILE_OK"
