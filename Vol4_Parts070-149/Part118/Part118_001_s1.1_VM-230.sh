# Run on: ai-defense-manager VM
# Run as: root
# Purpose: test that reproduces an exception leaking from an invalid principal value
# Changes: shadow test file only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_api_auth.py")
text = path.read_text()

marker = '\n\nif __name__ == "__main__":'
test = '''

    @patch(
        "app.core.api_auth.authenticate_token",
        side_effect=ValueError("Invalid principal ID"),
    )
    def test_identity_dependency_does_not_leak_invalid_principal_error(
        self, authenticate
    ):
        with self.assertRaises(HTTPException) as caught:
            require_identity("approve")(self.authorization)
        self.assertEqual(caught.exception.status_code, 401)
'''

if marker not in text:
    raise SystemExit("TEST_INSERTION_MARKER_NOT_FOUND")

if "test_identity_dependency_does_not_leak_invalid_principal_error" in text:
    raise SystemExit("TEST_ALREADY_EXISTS")

path.write_text(text.replace(marker, test + marker, 1))
print("TEST_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_auth.TestApiAuth.test_identity_dependency_does_not_leak_invalid_principal_error -v
