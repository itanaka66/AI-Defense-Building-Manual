# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 119 — Chapter 3: Tests for Invalid Principal ID Values
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add invalid principal ID value tests to the shadow
# Changes: only the shadow's test file

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_api_tokens.py")
source = path.read_text()

marker = "    def test_authenticate_returns_authenticated_identity(self):\n"

test = '''    def test_issue_rejects_invalid_principal_ids(self):
        invalid_ids = (
            "",
            " ",
            " operator-01",
            "operator-01 ",
            "x" * 129,
            "operator\\\\n01",
            "operator\\\\t01",
            "operator\\\\x0001",
            123,
            [],
            {},
        )

        for principal_id in invalid_ids:
            with self.subTest(principal_id=repr(principal_id)):
                with self.assertRaises(ValueError):
                    api_tokens.issue_token(
                        "invalid-principal",
                        {"read"},
                        30,
                        principal_id=principal_id,
                    )

'''

if marker not in source:
    raise SystemExit("TEST_INSERTION_POINT_NOT_FOUND")

if "test_issue_rejects_invalid_principal_ids" in source:
    raise SystemExit("TEST_ALREADY_EXISTS")

path.write_text(source.replace(marker, test + marker))
print("TEST_ADDED")
PY
