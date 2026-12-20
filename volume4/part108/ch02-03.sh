# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 108 — Chapter 2: Approval
# Section: 2.2 Rejecting Old Tokens
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow approval API integration tests
# Purpose: add a test rejecting old tokens without principal_id
# Changes: shadow test file only. Production is not changed

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_approval_integration.py")
source = path.read_text(encoding="utf-8")

needle = '''        cls.read_token_id, cls.read_token = api_tokens.issue_token(
            "isolated-read-test",
            {"read"},
            1,
            principal_id="read-only-operator",
        )
'''
addition = needle + '''        cls.legacy_token_id, cls.legacy_token = api_tokens.issue_token(
            "isolated-legacy-approval-test",
            {"approve"},
            1,
        )
'''
if needle not in source:
    raise SystemExit("TOKEN_FIXTURE_ANCHOR_NOT_FOUND")
source = source.replace(needle, addition, 1)

needle = '''    def test_missing_token_is_rejected(self):
        response = self.post(token=None)
        self.assertEqual(response.status_code, 401)
'''
addition = needle + '''
    def test_legacy_token_without_principal_is_rejected(self):
        response = self.post(token=self.legacy_token)
        self.assertEqual(response.status_code, 401)

        conn = sqlite3.connect(self.db_path)
        try:
            status = conn.execute(
                "SELECT status FROM action_proposals WHERE proposal_id=?",
                (self.proposal_id,),
            ).fetchone()[0]
            audit_count = conn.execute(
                "SELECT COUNT(*) FROM audit_logs WHERE target_id=?",
                (self.proposal_id,),
            ).fetchone()[0]
        finally:
            conn.close()

        self.assertEqual(status, "pending")
        self.assertEqual(audit_count, 0)
'''
if needle not in source:
    raise SystemExit("TEST_INSERTION_ANCHOR_NOT_FOUND")
source = source.replace(needle, addition, 1)

path.write_text(source, encoding="utf-8")
print("LEGACY_APPROVAL_TOKEN_REJECTION_TEST_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_approval_integration.py
