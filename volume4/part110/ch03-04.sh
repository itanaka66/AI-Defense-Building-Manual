# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 110 — Chapter 3: Token Management Tests
# Section: 3.2 Checking the Type of name
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add a regression test for an invalid name type
# Changes: shadow tests/test_api_tokens.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_api_tokens.py")
source = path.read_text()

marker = '''    def test_revoke_is_idempotent_and_audited_once(self):
'''

test = '''    def test_issue_rejects_non_string_name(self):
        for invalid_name in (None, 123):
            with self.subTest(name_type=type(invalid_name).__name__):
                with self.assertRaises(ValueError):
                    api_tokens.issue_token(
                        invalid_name,
                        {"read"},
                        30,
                    )

'''

if source.count(marker) != 1:
    raise SystemExit("TEST_INSERTION_POINT_NOT_UNIQUE")
if "def test_issue_rejects_non_string_name" in source:
    raise SystemExit("TEST_ALREADY_EXISTS")

path.write_text(source.replace(marker, test + marker, 1))
print("TOKEN_NAME_TYPE_REGRESSION_TEST_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_api_tokens.py
