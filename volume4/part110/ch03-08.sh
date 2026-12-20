# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 110 — Chapter 3: Token Management Tests
# Section: 3.4 Expiry and last_used_at
# Run on: VM 230
# Script 8 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the expected value of the last_used_at regression test
# Changes: shadow tests/test_api_tokens.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_api_tokens.py")
source = path.read_text()

old = '''        self.assertIsNone(
            api_tokens.authenticate_token(plaintext, "approve")
        )

        self.assertIsNotNone(
            next(
                item for item in api_tokens.list_tokens()
                if item["token_id"] == token_id
            )["last_used_at"]
        )
'''

new = '''        with self.assertRaises(PermissionError):
            api_tokens.authenticate_token(plaintext, "approve")

        self.assertIsNone(
            next(
                item for item in api_tokens.list_tokens()
                if item["token_id"] == token_id
            )["last_used_at"]
        )

        self.assertIsNotNone(
            api_tokens.authenticate_token(plaintext, "read")
        )

        self.assertIsNotNone(
            next(
                item for item in api_tokens.list_tokens()
                if item["token_id"] == token_id
            )["last_used_at"]
        )
'''

if source.count(old) != 1:
    raise SystemExit("EXPECTED_TEST_BLOCK_NOT_FOUND_OR_AMBIGUOUS")

path.write_text(source.replace(old, new, 1))
print("LAST_USED_TEST_EXPECTATION_FIXED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_api_tokens.py
