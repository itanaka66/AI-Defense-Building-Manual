# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 110 — Chapter 3: Token Management Tests
# Section: 3.3 Authentication Boundary Conditions
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add boundary condition tests for authenticate_token
# Changes: shadow tests/test_api_tokens.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_api_tokens.py")
source = path.read_text()

marker = '''    def test_revoke_is_idempotent_and_audited_once(self):
'''

tests = '''    def test_authenticate_returns_authenticated_identity(self):
        token_id, plaintext = api_tokens.issue_token(
            "auth-token",
            {"read"},
            30,
            principal_id="auth-operator",
        )

        identity = api_tokens.authenticate_token(plaintext, "read")

        self.assertEqual(
            identity,
            {
                "token_id": token_id,
                "principal_id": "auth-operator",
            },
        )

    def test_authenticate_rejects_wrong_secret(self):
        token_id, plaintext = api_tokens.issue_token(
            "wrong-secret-token",
            {"read"},
            30,
            principal_id="auth-operator",
        )
        wrong_token = token_id + ".wrong-secret"

        self.assertIsNone(
            api_tokens.authenticate_token(wrong_token, "read")
        )

    def test_authenticate_rejects_unassigned_principal(self):
        _, plaintext = api_tokens.issue_token(
            "legacy-token",
            {"read"},
            30,
        )

        self.assertIsNone(
            api_tokens.authenticate_token(plaintext, "read")
        )

    def test_authenticate_rejects_revoked_token(self):
        token_id, plaintext = api_tokens.issue_token(
            "revoked-token",
            {"read"},
            30,
            principal_id="auth-operator",
        )
        api_tokens.revoke_token(token_id)

        self.assertIsNone(
            api_tokens.authenticate_token(plaintext, "read")
        )

    def test_authenticate_rejects_insufficient_scope(self):
        _, plaintext = api_tokens.issue_token(
            "limited-token",
            {"read"},
            30,
            principal_id="auth-operator",
        )

        with self.assertRaises(PermissionError):
            api_tokens.authenticate_token(plaintext, "approve")

    def test_authenticate_rejects_unknown_scope(self):
        _, plaintext = api_tokens.issue_token(
            "known-scope-token",
            {"read"},
            30,
            principal_id="auth-operator",
        )

        self.assertIsNone(
            api_tokens.authenticate_token(plaintext, "unknown")
        )

'''

if source.count(marker) != 1:
    raise SystemExit("TEST_INSERTION_POINT_NOT_UNIQUE")
if "def test_authenticate_returns_authenticated_identity" in source:
    raise SystemExit("AUTHENTICATION_TESTS_ALREADY_ADDED")

path.write_text(source.replace(marker, tests + marker, 1))
print("TOKEN_AUTHENTICATION_TESTS_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_api_tokens.py
