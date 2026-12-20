# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 100 — Chapter 2: The Mock Execution Adapter
# Section: 2.2 Tests
# Run on: VM 230
# Script 2 of chapter 2 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env PYTHONPATH="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import unittest

from app.services.mock_execution_adapter import simulate_action


class MockExecutionAdapterTests(unittest.TestCase):
    def test_supported_actions(self):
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
                self.assertTrue(result["simulated"])
                self.assertFalse(result["external_action_performed"])
                self.assertEqual(result["action_type"], action)
                self.assertNotIn("succeeded", result)

    def test_invalid_block_parameters(self):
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


suite = unittest.defaultTestLoader.loadTestsFromTestCase(
    MockExecutionAdapterTests
)
result = unittest.TextTestRunner(verbosity=2).run(suite)
print("MOCK_ADAPTER_TESTS:", "PASS" if result.wasSuccessful() else "FAIL")
raise SystemExit(not result.wasSuccessful())
PY
