cd /opt/ai-defense-manager || exit 1

set -eu

echo "===== 1. CREATE EXECUTION TIMEOUT MONITOR CLI ====="
test ! -e app/cli/execution_timeout_monitor.py || {
    echo "ABORT: CLI file already exists"
    exit 1
}

cat > app/cli/execution_timeout_monitor.py <<'PY'
"""Periodic execution timeout monitor CLI."""

import argparse
import sys

from app.services.execution_gateway import (
    expire_stale_executions_from_database,
)


CLAIMED_TIMEOUT_SECONDS = 300
EXECUTING_TIMEOUT_SECONDS = 600


def run_monitor() -> dict:
    """Run one timeout-monitoring pass against the configured database."""
    return expire_stale_executions_from_database(
        claimed_timeout_seconds=CLAIMED_TIMEOUT_SECONDS,
        executing_timeout_seconds=EXECUTING_TIMEOUT_SECONDS,
    )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        prog="aidm-execution-timeout-monitor",
        description="AI Defense Manager execution timeout monitor",
    )
    parser.parse_args(argv)

    try:
        result = run_monitor()

        timed_out = result["timed_out"]
        recovery_required = result["recovery_required"]

        if not isinstance(timed_out, list):
            raise TypeError("Invalid timeout result")
        if not isinstance(recovery_required, list):
            raise TypeError("Invalid recovery result")

        print("EXECUTION_TIMEOUT_MONITOR=OK")
        print("CLAIMED_TIMEOUT_SECONDS=", CLAIMED_TIMEOUT_SECONDS)
        print("EXECUTING_TIMEOUT_SECONDS=", EXECUTING_TIMEOUT_SECONDS)
        print("TIMED_OUT_COUNT=", len(timed_out))
        print("RECOVERY_REQUIRED_COUNT=", len(recovery_required))
        print("EXECUTION_IDS=NOT_DISPLAYED")

        return 0

    except Exception as exc:
        print("EXECUTION_TIMEOUT_MONITOR=FAILED", file=sys.stderr)
        print("ERROR_TYPE=", type(exc).__name__, file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
PY

echo
echo "===== 2. CREATE ISOLATED CLI TESTS ====="
test ! -e tests/test_execution_timeout_monitor.py || {
    echo "ABORT: test file already exists"
    exit 1
}

cat > tests/test_execution_timeout_monitor.py <<'PY'
import contextlib
import io
import unittest
from unittest.mock import patch

from app.cli import execution_timeout_monitor as cli


class TestExecutionTimeoutMonitor(unittest.TestCase):
    def test_monitor_uses_approved_timeout_values(self):
        with patch.object(
            cli,
            "expire_stale_executions_from_database",
            return_value={
                "timed_out": [],
                "recovery_required": [],
            },
        ) as monitor:
            result = cli.run_monitor()

        self.assertEqual(result["timed_out"], [])
        monitor.assert_called_once_with(
            claimed_timeout_seconds=300,
            executing_timeout_seconds=600,
        )

    def test_success_reports_counts_without_execution_ids(self):
        output = io.StringIO()
        result_data = {
            "timed_out": ["execution-id-1"],
            "recovery_required": [
                "execution-id-2",
                "execution-id-3",
            ],
        }

        with (
            patch.object(
                cli,
                "expire_stale_executions_from_database",
                return_value=result_data,
            ),
            contextlib.redirect_stdout(output),
        ):
            result = cli.main([])

        self.assertEqual(result, 0)
        self.assertIn("EXECUTION_TIMEOUT_MONITOR=OK", output.getvalue())
        self.assertIn("CLAIMED_TIMEOUT_SECONDS= 300", output.getvalue())
        self.assertIn("EXECUTING_TIMEOUT_SECONDS= 600", output.getvalue())
        self.assertIn("TIMED_OUT_COUNT= 1", output.getvalue())
        self.assertIn("RECOVERY_REQUIRED_COUNT= 2", output.getvalue())
        self.assertIn("EXECUTION_IDS=NOT_DISPLAYED", output.getvalue())
        self.assertNotIn("execution-id-1", output.getvalue())
        self.assertNotIn("execution-id-2", output.getvalue())

    def test_empty_result_is_successful(self):
        output = io.StringIO()

        with (
            patch.object(
                cli,
                "expire_stale_executions_from_database",
                return_value={
                    "timed_out": [],
                    "recovery_required": [],
                },
            ),
            contextlib.redirect_stdout(output),
        ):
            result = cli.main([])

        self.assertEqual(result, 0)
        self.assertIn("TIMED_OUT_COUNT= 0", output.getvalue())
        self.assertIn("RECOVERY_REQUIRED_COUNT= 0", output.getvalue())

    def test_database_failure_returns_nonzero_without_details(self):
        output = io.StringIO()
        error_output = io.StringIO()

        with (
            patch.object(
                cli,
                "expire_stale_executions_from_database",
                side_effect=RuntimeError("sensitive database detail"),
            ),
            contextlib.redirect_stdout(output),
            contextlib.redirect_stderr(error_output),
        ):
            result = cli.main([])

        self.assertEqual(result, 1)
        self.assertIn("EXECUTION_TIMEOUT_MONITOR=FAILED", error_output.getvalue())
        self.assertIn("ERROR_TYPE= RuntimeError", error_output.getvalue())
        self.assertNotIn("sensitive database detail", error_output.getvalue())

    def test_invalid_result_shape_fails_safely(self):
        error_output = io.StringIO()

        with (
            patch.object(
                cli,
                "expire_stale_executions_from_database",
                return_value={"timed_out": "invalid"},
            ),
            contextlib.redirect_stderr(error_output),
        ):
            result = cli.main([])

        self.assertEqual(result, 1)
        self.assertIn("ERROR_TYPE= TypeError", error_output.getvalue())


if __name__ == "__main__":
    unittest.main()
PY

echo
echo "===== 3. COMPILE CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
    app/cli/execution_timeout_monitor.py \
    tests/test_execution_timeout_monitor.py
echo "COMPILE_EXIT=0"

echo
echo "===== 4. TARGETED TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover \
    -s tests \
    -p 'test_execution_timeout_monitor.py' \
    -v

echo
echo "===== 5. VERIFY CHANGED FILES ====="
stat -c '%n %U:%G %a' \
    app/cli/execution_timeout_monitor.py \
    tests/test_execution_timeout_monitor.py

echo
echo "===== 6. VERIFY API SERVICE STATE ====="
systemctl show ai-defense-manager.service \
    -p ActiveState -p SubState -p MainPID -p NRestarts
