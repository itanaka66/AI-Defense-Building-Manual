# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 114 — Chapter 2: Tests
# Section: 2.1 Creating the Test File
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add authentication and normal-case tests for the dry-run API
# Changes: shadow test file only. No changes to production

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat >> tests/test_dry_run_api.py <<'EOF'

    def test_authentication_is_required(self):
        response = self.post()
        self.assertEqual(response.status_code, 401, response.text)

    def test_execute_scope_is_required(self):
        response = self.post(self.read_token)
        self.assertEqual(response.status_code, 403, response.text)

    def test_approved_proposal_returns_simulation_only(self):
        before = self.db_counts()
        response = self.post(self.execute_token)

        self.assertEqual(response.status_code, 200, response.text)
        body = response.json()
        self.assertEqual(body["proposal_id"], self.proposal_id)
        self.assertEqual(body["outcome"], "simulated")
        self.assertTrue(body["simulated"])
        self.assertEqual(body["action_type"], "temporary_block_ip")
        self.assertFalse(body["external_action_performed"])
        self.assertTrue(body["approval_checked"])
        self.assertFalse(body["persistent_state_changed"])
        self.assertEqual(self.db_counts(), before)
EOF

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_dry_run_api.py
echo "PY_COMPILE_EXIT_CODE=$?"
