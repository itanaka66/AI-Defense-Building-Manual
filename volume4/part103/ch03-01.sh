# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 103 — Chapter 3: Aligning the Whole Test Suite
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_mock_execution_adapter.py only
# Purpose: remove the pytest dependency and verify the same 11 cases with unittest
# Changes: shadow test file only. The existing file is backed up
# No changes to the production environment, production DB or production services

set -e
cd /var/tmp/ai-defense-manager-shadow

cp -a tests/test_mock_execution_adapter.py \
  tests/test_mock_execution_adapter.py.pre-unittest

cat > tests/test_mock_execution_adapter.py <<'PY'
import unittest

from app.services.mock_execution_adapter import simulate_action


class MockExecutionAdapterTests(unittest.TestCase):
    def test_supported_actions_return_simulation_only(self):
        cases = [
            ("notify", {}),
            ("collect_evidence", {}),
            ("temporary_block_ip", {
                "target_ip": "8.8.8.8",
                "ttl_seconds": 300,
            }),
        ]

        for action, kwargs in cases:
            with self.subTest(action=action):
                result = simulate_action(action, **kwargs)
                self.assertEqual(result["outcome"], "simulated")
                self.assertIs(result["simulated"], True)
                self.assertIs(result["external_action_performed"], False)
                self.assertEqual(result["action_type"], action)
                self.assertNotIn("succeeded", result)

    def test_invalid_block_parameters_are_rejected(self):
        cases = [
            {"target_ip": "127.0.0.1", "ttl_seconds": 300},
            {"target_ip": "8.8.8.8", "ttl_seconds": 0},
            {"target_ip": "8.8.8.8", "ttl_seconds": 901},
            {"target_ip": "8.8.8.8", "ttl_seconds": True},
            {"target_ip": "invalid", "ttl_seconds": 300},
        ]

        for kwargs in cases:
            with self.subTest(kwargs=kwargs):
                with self.assertRaises(ValueError):
                    simulate_action("temporary_block_ip", **kwargs)

    def test_non_block_action_rejects_ip_metadata(self):
        with self.assertRaises(ValueError):
            simulate_action("notify", target_ip="8.8.8.8")

    def test_unknown_action_is_rejected(self):
        with self.assertRaises(ValueError):
            simulate_action("execute_shell_command")

    def test_block_requires_target_ip(self):
        with self.assertRaises(ValueError):
            simulate_action("temporary_block_ip", ttl_seconds=300)


if __name__ == "__main__":
    unittest.main()
PY

echo "===== MOCK ADAPTER TEST ====="
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_mock_execution_adapter -v

echo
echo "===== FULL SHADOW TEST SUITE ====="
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest discover -s tests -p 'test_*.py' -v
