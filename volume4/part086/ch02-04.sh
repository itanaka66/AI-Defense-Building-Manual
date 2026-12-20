# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 2: The Scheduled CLI and Timer
# Section: 2.2 Building the CLI
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

cat > app/cli/dependency_monitor.py <<'PY'
"""Read-only external dependency monitoring CLI."""

import asyncio
import sys

from app.services.dependency_monitor import get_dependency_status


def run_monitor() -> dict:
    return asyncio.run(get_dependency_status())


def main(argv: list[str] | None = None) -> int:
    import argparse

    parser = argparse.ArgumentParser(
        prog="aidm-dependency-monitor",
        description="AI Defense Manager dependency monitor",
    )
    parser.parse_args(argv)

    try:
        result = run_monitor()
        dependencies = result.get("dependencies")

        if not isinstance(dependencies, dict):
            raise TypeError("Invalid dependency result")

        required = {"database", "ollama", "wazuh_relay"}
        if not required.issubset(dependencies):
            raise TypeError("Missing dependency result")

        print("DEPENDENCY_MONITOR=" + str(result.get("status", "unknown")).upper())

        for name in sorted(required):
            item = dependencies[name]
            if not isinstance(item, dict):
                raise TypeError("Invalid dependency item")
            print(
                f"{name.upper()}: "
                f"status={item.get('status', 'unknown')} "
                f"code={item.get('code', 'unknown')} "
                f"latency_ms={item.get('latency_ms', -1)}"
            )

        if result.get("status") == "ok" and all(
            dependencies[name].get("status") == "ok"
            for name in required
        ):
            return 0

        return 1

    except Exception as exc:
        print("DEPENDENCY_MONITOR=FAILED", file=sys.stderr)
        print("ERROR_TYPE=" + type(exc).__name__, file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
PY

cat > tests/test_dependency_monitor_cli.py <<'PY'
import unittest
from unittest.mock import patch

from app.cli import dependency_monitor


class TestDependencyMonitorCLI(unittest.TestCase):
    def setUp(self):
        self.healthy = {
            "status": "ok",
            "dependencies": {
                name: {
                    "status": "ok",
                    "code": "reachable",
                    "latency_ms": 10,
                }
                for name in ("database", "ollama", "wazuh_relay")
            },
        }

    @patch("app.cli.dependency_monitor.run_monitor")
    def test_healthy_dependencies_return_zero(self, monitor):
        monitor.return_value = self.healthy
        self.assertEqual(dependency_monitor.main([]), 0)

    @patch("app.cli.dependency_monitor.run_monitor")
    def test_degraded_dependencies_return_one(self, monitor):
        result = self.healthy.copy()
        result["status"] = "degraded"
        result["dependencies"] = {
            **self.healthy["dependencies"],
            "ollama": {
                "status": "unavailable",
                "code": "timeout",
                "latency_ms": 3000,
            },
        }
        monitor.return_value = result
        self.assertEqual(dependency_monitor.main([]), 1)

    @patch("app.cli.dependency_monitor.run_monitor")
    def test_invalid_result_returns_one(self, monitor):
        monitor.return_value = {}
        self.assertEqual(dependency_monitor.main([]), 1)

    @patch("app.cli.dependency_monitor.run_monitor")
    def test_exception_returns_one(self, monitor):
        monitor.side_effect = RuntimeError("internal detail")
        self.assertEqual(dependency_monitor.main([]), 1)


if __name__ == "__main__":
    unittest.main()
PY

echo "===== DEPENDENCY CLI TESTS ====="
./venv/bin/python -m unittest tests.test_dependency_monitor_cli -v 2>&1 | tail -25
TEST_RC=${PIPESTATUS[0]}

echo
echo "===== SYNTAX CHECK ====="
./venv/bin/python -m py_compile \
  app/cli/dependency_monitor.py \
  tests/test_dependency_monitor_cli.py
SYNTAX_RC=$?

echo
echo "TEST_EXIT_CODE=$TEST_RC"
echo "SYNTAX_EXIT_CODE=$SYNTAX_RC"
