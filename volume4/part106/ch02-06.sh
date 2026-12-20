# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 2: Adding executor_principal_id
# Section: 2.3 The execute Scope
# Run on: VM 230
# Script 6 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/api_tokens.py and API authentication tests
# Purpose: allow the execute scope and check regression of existing scopes
# Changes: 2 shadow source files only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/api_tokens.py")
text = path.read_text()

old = 'ALLOWED_SCOPES = frozenset({"read", "analyze", "approve", "recovery", "verify"})'
new = 'ALLOWED_SCOPES = frozenset({"read", "analyze", "approve", "recovery", "verify", "execute"})'

if text.count(old) != 1:
    raise SystemExit("SCOPE_ANCHOR_NOT_UNIQUE")

path.write_text(text.replace(old, new, 1))

test_path = Path("tests/test_api_auth.py")
tests = test_path.read_text()

anchor = '''    @patch(
        "app.core.api_auth.authenticate_token",
        return_value={
            "token_id": "a" * 32,
            "principal_id": "principal-1",
        },
    )
    def test_identity_dependency_returns_token_and_principal(self, authenticate):
'''

addition = '''    @patch(
        "app.core.api_auth.authenticate_token",
        return_value={
            "token_id": "a" * 32,
            "principal_id": "executor-1",
        },
    )
    def test_execute_identity_dependency_returns_principal(self, authenticate):
        result = require_identity("execute")(self.authorization)
        self.assertEqual(result["principal_id"], "executor-1")
        authenticate.assert_called_once_with(self.token, "execute")

'''

if tests.count(anchor) != 1:
    raise SystemExit("AUTH_TEST_ANCHOR_NOT_UNIQUE")

test_path.write_text(tests.replace(anchor, addition + anchor, 1))

print("EXECUTE_SCOPE_ADDED")
print("EXECUTE_IDENTITY_TEST_ADDED")
PY

# Syntax check and related authentication tests
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/api_tokens.py tests/test_api_auth.py

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_auth -v
