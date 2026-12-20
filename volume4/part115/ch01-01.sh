# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 1: The Mock Execution Adapter
# Section: 1.1 Reproducing the Type Error
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add boundary tests for an invalid action_type type
# Changes: shadow test file only. No changes to production

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat >> tests/test_mock_execution_adapter.py <<'EOF'

    def test_non_string_action_type_is_rejected_cleanly(self):
        for action in (None, [], {}, 123):
            with self.subTest(action=action):
                with self.assertRaises(ValueError):
                    simulate_action(action)
EOF

/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_mock_execution_adapter
