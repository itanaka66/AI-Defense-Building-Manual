# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 114 — Chapter 2: Tests
# Section: 2.1 Creating the Test File
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add approval-state and existence tests for the dry-run API
# Changes: shadow test file only. No changes to production

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat >> tests/test_dry_run_api.py <<'EOF'

    def test_unapproved_proposal_returns_conflict(self):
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

        response = self.post(self.execute_token)
        self.assertEqual(response.status_code, 409, response.text)

    def test_pending_approval_returns_conflict(self):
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

        response = self.post(self.execute_token)
        self.assertEqual(response.status_code, 409, response.text)

    def test_missing_proposal_returns_not_found(self):
        self.proposal_id = str(uuid4())
        response = self.post(self.execute_token)
        self.assertEqual(response.status_code, 404, response.text)
EOF

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_dry_run_api.py
echo "PY_COMPILE_EXIT_CODE=$?"
