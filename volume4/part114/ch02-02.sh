# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 114 — Chapter 2: Tests
# Section: 2.1 Creating the Test File
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add common processing for the dry-run API tests
# Changes: shadow test file only. No changes to production

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat >> tests/test_dry_run_api.py <<'EOF'

    def setUp(self):
        self.proposal_id = str(uuid4())
        conn = sqlite3.connect(self.db_path)
        try:
            conn.execute(
                """
                INSERT INTO action_proposals (
                    proposal_id, status, action_type, target_ip,
                    ttl_seconds, requires_human_approval
                ) VALUES (?, 'approved', 'temporary_block_ip',
                          '8.8.8.8', 300, 1)
                """,
                (self.proposal_id,),
            )
            conn.execute(
                """
                INSERT INTO action_approvals (
                    approval_id, proposal_id, decision
                ) VALUES (?, ?, 'approved')
                """,
                (str(uuid4()), self.proposal_id),
            )
            conn.commit()
        finally:
            conn.close()

    def post(self, token=None):
        headers = {}
        if token is not None:
            headers["Authorization"] = f"Bearer {token}"
        return self.client.post(
            f"/api/v1/executions/proposals/{self.proposal_id}/dry-run",
            headers=headers,
        )

    def db_counts(self):
        conn = sqlite3.connect(self.db_path)
        try:
            executions = conn.execute(
                "SELECT COUNT(*) FROM execution_records"
            ).fetchone()[0]
            audits = conn.execute(
                "SELECT COUNT(*) FROM audit_logs"
            ).fetchone()[0]
            return executions, audits
        finally:
            conn.close()
EOF

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_dry_run_api.py
echo "PY_COMPILE_EXIT_CODE=$?"
