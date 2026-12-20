# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 2: The Execution Gateway
# Section: 2.2 Tests of the Type Check
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add invalid-type tests for _validate_action
# Changes: shadow test file only. No changes to production

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("tests/test_execution_gateway.py")
text = p.read_text()

marker = "\n\nif __name__ == '__main__':"
if marker not in text:
    marker = '\n\nif __name__ == "__main__":'

assert marker in text
assert "def test_validate_action_rejects_non_string_action_type" not in text

method = '''
    def test_validate_action_rejects_non_string_action_type(self):
        for action in (None, [], {}, 123):
            with self.subTest(action=action):
                row = {
                    "action_type": action,
                    "target_ip": None,
                    "ttl_seconds": None,
                    "requires_human_approval": 1,
                }
                with self.assertRaises(ExecutionIntegrityError):
                    _validate_action(row)
'''

text = text.replace(marker, "\n" + method + marker, 1)
p.write_text(text)
print("GATEWAY_BOUNDARY_TEST_ADDED")
PY
