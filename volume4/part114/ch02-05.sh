# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 114 — Chapter 2: Tests
# Section: 2.1 Creating the Test File
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify that the dry-run API does not write execution or audit records
# Changes: shadow test file only. No changes to production

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat >> tests/test_dry_run_api.py <<'EOF'

    def test_dry_run_does_not_write_execution_or_audit_records(self):
        before = self.db_counts()

        response = self.post(self.execute_token)

        self.assertEqual(response.status_code, 200, response.text)
        self.assertEqual(self.db_counts(), before)
EOF

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_dry_run_api.py
echo "PY_COMPILE_EXIT_CODE=$?"
