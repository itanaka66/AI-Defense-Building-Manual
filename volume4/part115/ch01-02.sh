# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 1: The Mock Execution Adapter
# Section: 1.1 Reproducing the Type Error
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: move the boundary tests to the correct position
# Changes: shadow test file only. No changes to production

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("tests/test_mock_execution_adapter.py")
text = p.read_text()

method = '''
    def test_non_string_action_type_is_rejected_cleanly(self):
        for action in (None, [], {}, 123):
            with self.subTest(action=action):
                with self.assertRaises(ValueError):
                    simulate_action(action)
'''

text = text.replace(method, "")
marker = '\n\nif __name__ == "__main__":'
assert marker in text
text = text.replace(marker, "\n" + method + marker, 1)

p.write_text(text)
print("BOUNDARY_TEST_REPOSITIONED")
PY
