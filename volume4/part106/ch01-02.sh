# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 1: A Common Authentication Dependency
# Section: 1.2 Tests
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_api_auth.py only
# Purpose: add unit tests of the new common authentication dependency
# Changes: 1 shadow test file. The application, DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_api_auth.py")
source = path.read_text()

source = source.replace(
    "from app.core.api_auth import require_scope, require_verifier",
    "from app.core.api_auth import require_identity, require_scope, require_verifier",
)

marker = '\n\nif __name__ == "__main__":'
addition = '''

    @patch(
        "app.core.api_auth.authenticate_token",
        return_value={
            "token_id": "a" * 32,
            "principal_id": "principal-1",
        },
    )
    def test_identity_dependency_returns_token_and_principal(self, authenticate):
        result = require_identity("approve")(self.authorization)
        self.assertEqual(
            result,
            {
                "token_id": self.token_id,
                "principal_id": "principal-1",
            },
        )
        authenticate.assert_called_once_with(self.token, "approve")

    @patch("app.core.api_auth.authenticate_token", return_value=None)
    def test_identity_dependency_rejects_unassigned_token(self, authenticate):
        with self.assertRaises(HTTPException) as caught:
            require_identity("approve")(self.authorization)
        self.assertEqual(caught.exception.status_code, 401)

    @patch(
        "app.core.api_auth.authenticate_token",
        side_effect=PermissionError("insufficient scope"),
    )
    def test_identity_dependency_rejects_insufficient_scope(self, authenticate):
        with self.assertRaises(HTTPException) as caught:
            require_identity("approve")(self.authorization)
        self.assertEqual(caught.exception.status_code, 403)

    @patch(
        "app.core.api_auth.authenticate_token",
        side_effect=sqlite3.OperationalError("database unavailable"),
    )
    def test_identity_dependency_handles_database_error(self, authenticate):
        with self.assertRaises(HTTPException) as caught:
            require_identity("approve")(self.authorization)
        self.assertEqual(caught.exception.status_code, 503)
'''

if marker not in source:
    raise SystemExit("TEST_INSERTION_MARKER_NOT_FOUND")
if "test_identity_dependency_returns_token_and_principal" in source:
    raise SystemExit("TESTS_ALREADY_ADDED")

path.write_text(source.replace(marker, addition + marker))
print("AUTH_IDENTITY_TESTS_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_api_auth.py
