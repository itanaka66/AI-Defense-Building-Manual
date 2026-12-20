# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 103 — Chapter 4: Making Authentication Common
# Section: 4.2 Minimizing the Return Value and Creating Dedicated Tests
# Run on: VM 230
# Script 3 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/core/api_auth.py, shadow tests/test_api_auth.py
# Purpose: minimize the return value and add dedicated authentication tests
# Changes: 1 shadow source file, 1 test file
# No changes to production source, production DB or production services

set -e
cd /var/tmp/ai-defense-manager-shadow

# Change the return value of the common authentication function to the token ID only
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/core/api_auth.py")
source = path.read_text(encoding="utf-8")

source = source.replace(
    ") -> tuple[str, str]:\n"
    '    """Validate a Bearer token and return its token ID and plaintext token."""',
    ") -> str:\n"
    '    """Validate a Bearer token and return its token ID."""',
)
source = source.replace(
    "    return token_id, token\n",
    "    return token_id\n",
)
source = source.replace(
    '        token_id, _ = _authenticate_bearer(authorization, "verify")\n'
    "        return token_id",
    '        return _authenticate_bearer(authorization, "verify")',
)

if "tuple[str, str]" in source or "return token_id, token" in source:
    raise SystemExit("Unexpected old return pattern remains")

path.write_text(source, encoding="utf-8")
print("AUTH_RETURN_VALUE_MINIMIZED")
PY

# Add unit tests of the authentication dependency functions (no DB or real tokens used)
cat > tests/test_api_auth.py <<'PY'
import sqlite3
import unittest
from unittest.mock import patch

from fastapi import HTTPException

from app.core.api_auth import require_scope, require_verifier


class TestApiAuth(unittest.TestCase):
    def setUp(self):
        self.token_id = "a" * 32
        self.token = self.token_id + ".test-secret"
        self.authorization = "Bearer " + self.token

    @patch("app.core.api_auth.verify_token", return_value=True)
    def test_scope_dependency_accepts_valid_token(self, verify):
        result = require_scope("read")(self.authorization)
        self.assertIsNone(result)
        verify.assert_called_once_with(self.token, "read")

    @patch("app.core.api_auth.verify_token", return_value=True)
    def test_verifier_returns_only_token_id(self, verify):
        result = require_verifier()(self.authorization)
        self.assertEqual(result, self.token_id)
        self.assertIsInstance(result, str)
        verify.assert_called_once_with(self.token, "verify")

    def test_missing_authorization_returns_401(self):
        with self.assertRaises(HTTPException) as caught:
            require_verifier()(None)
        self.assertEqual(caught.exception.status_code, 401)

    def test_malformed_authorization_returns_401(self):
        for value in ("Basic abc", "Bearer", "Bearer malformed", 
                      "Bearer " + self.token + " "):
            with self.subTest(value=value):
                with self.assertRaises(HTTPException) as caught:
                    require_verifier()(value)
                self.assertEqual(caught.exception.status_code, 401)

    @patch("app.core.api_auth.verify_token", return_value=False)
    def test_invalid_token_returns_401(self, verify):
        with self.assertRaises(HTTPException) as caught:
            require_verifier()(self.authorization)
        self.assertEqual(caught.exception.status_code, 401)

    @patch(
        "app.core.api_auth.verify_token",
        side_effect=PermissionError("insufficient scope"),
    )
    def test_insufficient_scope_returns_403(self, verify):
        with self.assertRaises(HTTPException) as caught:
            require_scope("read")(self.authorization)
        self.assertEqual(caught.exception.status_code, 403)

    @patch(
        "app.core.api_auth.verify_token",
        side_effect=sqlite3.OperationalError("database unavailable"),
    )
    def test_database_error_returns_503(self, verify):
        with self.assertRaises(HTTPException) as caught:
            require_verifier()(self.authorization)
        self.assertEqual(caught.exception.status_code, 503)


if __name__ == "__main__":
    unittest.main()
PY

chown ai-defense:ai-defense app/core/api_auth.py tests/test_api_auth.py
chmod 0640 app/core/api_auth.py tests/test_api_auth.py

echo "===== AUTH SOURCE SYNTAX ====="
runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import ast
from pathlib import Path

for name in ("app/core/api_auth.py", "tests/test_api_auth.py"):
    ast.parse(Path(name).read_text(encoding="utf-8"), filename=name)
print("AUTH_FILES_SYNTAX_OK")
PY

echo
echo "===== DEDICATED AUTH TESTS ====="
runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python \
  -m unittest discover -s tests -p 'test_api_auth.py' -v
