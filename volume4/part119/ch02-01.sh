# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 119 — Chapter 2: Tests for the Authorization Header
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add invalid-header tests for identity authentication
# Changes: shadow test file only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_api_auth.py")
source = path.read_text()

marker = '    @patch("app.core.api_auth.authenticate_token", return_value=None)\n'

addition = '''    def test_identity_dependency_rejects_malformed_authorization(self):
        invalid_values = (
            None,
            "Basic abc",
            "Bearer",
            "Bearer ",
            "Bearer malformed",
            self.authorization + " ",
        )

        for value in invalid_values:
            with self.subTest(value=value):
                with self.assertRaises(HTTPException) as caught:
                    require_identity("approve")(value)
                self.assertEqual(caught.exception.status_code, 401)

'''

if addition in source:
    raise SystemExit("Test block already exists")

if marker not in source:
    raise SystemExit("Insertion marker not found; file unchanged")

path.write_text(source.replace(marker, addition + marker, 1))
print("TEST_ADDED")
PY
