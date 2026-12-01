---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 83: Watching for Execution Timeouts on a Schedule"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 83 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 80 we built the function that finds timed-out executions (`expire_stale_executions_from_database()`). Here we run it on a schedule with a systemd timer.

| Item | Setting |
|---|---|
| Timeout for reserved (`claimed`) | `timed_out` after 300 seconds |
| Timeout for running (`executing`) | `recovery_required` after 600 seconds |
| Watch interval | 60 seconds (the first run 2 minutes after boot) |
| User | `ai-defense` |
| Method | an independent systemd oneshot service and timer |

The existing `ai-defense-manager.service` is not changed or restarted. No external defensive actions are taken and recovery is not finalized automatically.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: Reviewing the Execution Gateway

## 1.1 How Cancellation, Recovery and Timeouts Work

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. CANCELLATION IMPLEMENTATION ====="
sed -n '400,530p' app/services/execution_gateway.py

echo
echo "===== 2. RECOVERY IMPLEMENTATION ====="
sed -n '525,665p' app/services/execution_gateway.py

echo
echo "===== 3. TIMEOUT IMPLEMENTATION ====="
sed -n '660,805p' app/services/execution_gateway.py

echo
echo "===== 4. DATABASE WRAPPERS ====="
sed -n '790,880p' app/services/execution_gateway.py

echo
echo "===== 5. EXECUTION TEST CASE INVENTORY ====="
grep -nE '^[[:space:]]*def test_' tests/test_execution_gateway.py

echo
echo "===== 6. EXECUTION API ROUTES ====="
grep -RInE 'execution|recovery|cancel' app/api \
  --include='*.py'
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. RECOVERY API ====="
sed -n '1,180p' app/api/recovery.py

echo
echo "===== 2. TIMEOUT CALL SITES ====="
grep -RInE 'expire_stale_executions(_from_database)?' \
  app tests \
  --include='*.py'

echo
echo "===== 3. CANCELLATION CALL SITES ====="
grep -RInE 'request_execution_cancel(_from_database)?|confirm_execution_cancel(_from_database)?' \
  app tests \
  --include='*.py'

echo
echo "===== 4. BACKGROUND TASK AND SCHEDULER REFERENCES ====="
grep -RInE 'BackgroundTasks|add_task|asyncio.create_task|APScheduler|schedule|scheduler|lifespan' \
  app \
  --include='*.py'

echo
echo "===== 5. RECOVERY API TESTS ====="
grep -RInE 'recovery_actor|resolve_recovery|external_state_confirmed' \
  tests \
  --include='*.py'
```

The design was in order: a cancellation request during execution stays at `cancel_requested` without being mistaken for a completed stop, timeouts while running or while cancellation is requested become `recovery_required`, and `recovery_required` is not finalized automatically. On the other hand, **there was no mechanism to call the timeout-finding function on a schedule**.

## 1.2 The Person in Charge in the Recovery API

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. API AUTHENTICATION ====="
sed -n '1,260p' app/core/api_auth.py

echo
echo "===== 2. APPLICATION LIFESPAN ====="
sed -n '75,145p' app/main.py

echo
echo "===== 3. RECOVERY API TESTS ====="
sed -n '1,180p' tests/test_recovery_api.py

echo
echo "===== 4. EXECUTION ROUTER INVENTORY ====="
find app/api -maxdepth 2 -type f -name '*.py' -print
```

In the recovery API, `require_scope("recovery")` first checks authentication and scope, and the token ID is taken from the same Authorization header as the person in charge. It does not take the person in charge from the request body, so there was no problem.

# Chapter 2: Deciding How to Watch

## 2.1 The Current systemd Units and Timers

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXISTING SYSTEMD TIMERS ====="
systemctl list-timers --all --no-pager

echo
echo "===== 2. PROJECT SYSTEMD UNITS ====="
systemctl list-unit-files --type=service --no-pager | grep -Ei 'ai-defense|execution|security' || true
systemctl list-unit-files --type=timer --no-pager | grep -Ei 'ai-defense|execution|security' || true

echo
echo "===== 3. CURRENT SERVICE CONFIGURATION ====="
systemctl cat ai-defense-manager.service

echo
echo "===== 4. CRON CONFIGURATION ====="
for f in /etc/crontab /etc/cron.d/*; do
    [ -f "$f" ] || continue
    echo "--- $f ---"
    sed -n '1,160p' "$f"
done

echo
echo "===== 5. TIMEOUT SETTINGS AND REFERENCES ====="
grep -RInE 'claimed_timeout|executing_timeout|timeout_seconds|expire_stale' \
  app tests \
  --include='*.py' \
  --include='*.toml' \
  --include='*.yaml' \
  --include='*.yml' \
  --include='*.ini' \
  --include='*.env.example' 2>/dev/null || true

echo
echo "===== 6. PROJECT CLI / SCRIPT INVENTORY ====="
find . -maxdepth 3 -type f \
  \( -path './venv/*' -o -path './.pytest_cache/*' \) -prune -o \
  \( -name '*cli*.py' -o -name '*worker*.py' -o -name '*monitor*.py' -o -name '*.sh' \) \
  -type f -print | sort
```

> **Run on: VM 230**

```bash
echo "===== 1. EXISTING FSS TIMER ====="
systemctl cat ai-defense-fss-verify.timer

echo
echo "===== 2. EXISTING FSS SERVICE ====="
systemctl cat ai-defense-fss-verify.service

echo
echo "===== 3. DATABASE CONNECTION ====="
grep -nE 'DB_PATH|def _connection|sqlite3.connect|timeout=' \
  /opt/ai-defense-manager/app/services/analysis_history.py

echo
echo "===== 4. DATABASE AND DIRECTORY PERMISSIONS ====="
namei -l /opt/ai-defense-manager/data
ls -ld /opt/ai-defense-manager /opt/ai-defense-manager/data
ls -l /opt/ai-defense-manager/data

echo
echo "===== 5. APPLICATION CONFIGURATION ====="
sed -n '1,180p' /opt/ai-defense-manager/app/core/config.py

echo
echo "===== 6. PROJECT PYTHON ENTRY POINTS ====="
find /opt/ai-defense-manager/app -maxdepth 3 -type f -name '*.py' -print | sort

echo
echo "===== 7. SERVICE USER ====="
id ai-defense
```

There is already `ai-defense-fss-verify.timer` (Part 66), so watching with an independent systemd timer fits how this VM is operated.

## 2.2 Whether the Service User Can Use the DB

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. DATABASE CONNECTION IMPLEMENTATION ====="
sed -n '1,145p' app/services/analysis_history.py

echo
echo "===== 2. EXECUTION SCHEMA ====="
sed -n '1,110p' app/services/execution_gateway.py

echo
echo "===== 3. DATABASE CONNECTION AS SERVICE USER ====="
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.services.analysis_history import DB_PATH, _connection
from app.services.execution_gateway import expire_stale_executions_from_database

print("IMPORT_OK")
print("DB_PATH:", DB_PATH)
print("DB_EXISTS:", DB_PATH.is_file())
print("DB_PARENT_ACCESS:", DB_PATH.parent.is_dir())
print("TIMEOUT_FUNCTION:", callable(expire_stale_executions_from_database))
PY

echo
echo "===== 4. SYSTEMD VERSION ====="
systemd --version | head -n 1

echo
echo "===== 5. SERVICE USER WRITE ACCESS ====="
runuser -u ai-defense -- test -r /opt/ai-defense-manager/data/ai-defense.db \
  && echo "DB_READ_ACCESS=OK" \
  || echo "DB_READ_ACCESS=FAILED"
runuser -u ai-defense -- test -w /opt/ai-defense-manager/data \
  && echo "DB_DIRECTORY_WRITE_ACCESS=OK" \
  || echo "DB_DIRECTORY_WRITE_ACCESS=FAILED"
```

The DB directory is `ai-defense:ai-defense` and the DB file is `0600`, so the `ai-defense` user can read and write them. systemd is 255 and can use oneshot services and timers.

# Chapter 3: Building the Watch CLI

## 3.1 How the Existing CLIs and Tests Are Built

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXISTING CLI STYLE ====="
sed -n '1,280p' app/cli/api_tokens.py

echo
echo "===== 2. CLI SECURITY TEST STYLE ====="
sed -n '1,300p' tests/test_api_token_cli.py

echo
echo "===== 3. EXECUTION TEST FIXTURE ====="
sed -n '1,115p' tests/test_execution_gateway.py

echo
echo "===== 4. DATABASE WRAPPER TESTS ====="
sed -n '300,390p' tests/test_execution_gateway.py

echo
echo "===== 5. PYTHON PROJECT CONFIGURATION ====="
ls -la
for f in pyproject.toml setup.cfg setup.py pytest.ini; do
    if [ -f "$f" ]; then
        echo "--- $f ---"
        sed -n '1,200p' "$f"
    fi
done

echo
echo "===== 6. CURRENT SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. TIMEOUT DATABASE WRAPPER ====="
sed -n '640,825p' app/services/execution_gateway.py

echo
echo "===== 2. TIMEOUT FUNCTION RETURN VALUE ====="
sed -n '660,785p' app/services/execution_gateway.py

echo
echo "===== 3. EXISTING TIMEOUT TESTS ====="
grep -n -A35 -B8 "expire_stale_executions" tests/test_execution_gateway.py

echo
echo "===== 4. CLI PACKAGE ====="
ls -la app/cli
find app/cli -maxdepth 1 -type f -printf '%f\n' | sort

echo
echo "===== 5. PYTHON MODULE IMPORT CHECK ====="
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.services.execution_gateway import (
    expire_stale_executions_from_database,
)
import inspect

print("IMPORT_OK")
print("SIGNATURE:", inspect.signature(
    expire_stale_executions_from_database
))
PY
```

The existing CLIs use `argparse` and `unittest`, and `expire_stale_executions_from_database()` for the production DB already exists. The timeout function returns lists of the IDs of executions moved to `timed_out` and `recovery_required`, so the CLI shows no IDs or DB contents, only the counts moved. The tests replace the DB function with a stand-in, cutting off the path to the production DB itself.

## 3.2 Building and Testing It

We create only two files: the new `app/cli/execution_timeout_monitor.py` and `tests/test_execution_timeout_monitor.py`.

> **Run on: VM 230**

```bash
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
```

1 test failed. The return value was checked in the wrong order: `result["recovery_required"]` was read first, so when the key was missing it raised `KeyError` instead of the expected `TypeError`. We fix it to check first that the return value is a dictionary and has the required keys.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1
set -eu

echo "===== 1. PATCH RESULT VALIDATION ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/cli/execution_timeout_monitor.py")
s = p.read_text()

old = '''        timed_out = result["timed_out"]
        recovery_required = result["recovery_required"]

        if not isinstance(timed_out, list):
            raise TypeError("Invalid timeout result")
        if not isinstance(recovery_required, list):
            raise TypeError("Invalid recovery result")
'''

new = '''        if not isinstance(result, dict):
            raise TypeError("Invalid monitor result")

        if not {"timed_out", "recovery_required"}.issubset(result):
            raise TypeError("Missing monitor result fields")

        timed_out = result["timed_out"]
        recovery_required = result["recovery_required"]

        if not isinstance(timed_out, list):
            raise TypeError("Invalid timeout result")
        if not isinstance(recovery_required, list):
            raise TypeError("Invalid recovery result")
'''

if old not in s:
    raise SystemExit("PATCH_ABORTED: expected source block not found")

p.write_text(s.replace(old, new, 1))
print("PATCH_APPLIED")
PY

echo
echo "===== 2. COMPILE CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
    app/cli/execution_timeout_monitor.py \
    tests/test_execution_timeout_monitor.py
echo "COMPILE_EXIT=0"

echo
echo "===== 3. TARGETED TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover \
    -s tests -p 'test_execution_timeout_monitor.py' -v

echo
echo "===== 4. API SERVICE STATE ====="
systemctl show ai-defense-manager.service \
    -p ActiveState -p SubState -p MainPID -p NRestarts
```

All 5 watch CLI tests passed (input validation, the 300- and 600-second settings, printing only counts, and not printing information on errors).

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1
set -eu

echo "===== 1. FULL TEST SUITE ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover \
    -s tests -v

echo
echo "===== 2. EXISTING FSS SERVICE UNIT ====="
systemctl cat ai-defense-fss-verify.service

echo
echo "===== 3. EXISTING FSS TIMER UNIT ====="
systemctl cat ai-defense-fss-verify.timer

echo
echo "===== 4. NEW CLI FILE ACCESS ====="
namei -l /opt/ai-defense-manager/app/cli/execution_timeout_monitor.py
runuser -u ai-defense -- test -r \
    /opt/ai-defense-manager/app/cli/execution_timeout_monitor.py \
    && echo "CLI_READ_ACCESS=OK" \
    || echo "CLI_READ_ACCESS=FAILED"

echo
echo "===== 5. API SERVICE STATE ====="
systemctl show ai-defense-manager.service \
    -p ActiveState -p SubState -p MainPID -p NRestarts
```

All 207 passed.

# Chapter 4: Running It with a Timer

## 4.1 Creating the Service and Timer

We create two files, `ai-defense-execution-timeout.service` (oneshot) and `ai-defense-execution-timeout.timer`, and check them statically. At this stage the timer is not enabled and `daemon-reload` is not run.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1
set -eu

echo "===== 1. CHECK TARGET FILES ====="
for f in \
  /etc/systemd/system/ai-defense-execution-timeout.service \
  /etc/systemd/system/ai-defense-execution-timeout.timer
do
    if [ -e "$f" ] || [ -L "$f" ]; then
        echo "ABORT: target already exists: $f"
        exit 1
    fi
done
echo "TARGETS_AVAILABLE=YES"

echo
echo "===== 2. CREATE ONESHOT SERVICE ====="
cat > /etc/systemd/system/ai-defense-execution-timeout.service <<'EOF'
[Unit]
Description=AI Defense Execution Timeout Monitor
After=local-fs.target

[Service]
Type=oneshot
User=ai-defense
Group=ai-defense
WorkingDirectory=/opt/ai-defense-manager
ExecStart=/opt/ai-defense-manager/venv/bin/python -m app.cli.execution_timeout_monitor
TimeoutStartSec=2min
UMask=0077

NoNewPrivileges=yes
PrivateTmp=yes
PrivateDevices=yes
PrivateNetwork=yes
ProtectSystem=strict
ProtectHome=yes
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes
LockPersonality=yes
MemoryDenyWriteExecute=yes
RestrictSUIDSGID=yes
CapabilityBoundingSet=
ReadWritePaths=/opt/ai-defense-manager/data
EOF
chmod 0644 /etc/systemd/system/ai-defense-execution-timeout.service
echo "SERVICE_FILE_CREATED"

echo
echo "===== 3. CREATE TIMER ====="
cat > /etc/systemd/system/ai-defense-execution-timeout.timer <<'EOF'
[Unit]
Description=Periodic AI Defense Execution Timeout Monitoring

[Timer]
OnBootSec=2min
OnUnitActiveSec=60s
AccuracySec=10s
Unit=ai-defense-execution-timeout.service

[Install]
WantedBy=timers.target
EOF
chmod 0644 /etc/systemd/system/ai-defense-execution-timeout.timer
echo "TIMER_FILE_CREATED"

echo
echo "===== 4. STATIC UNIT VALIDATION ====="
systemd-analyze verify \
  /etc/systemd/system/ai-defense-execution-timeout.service \
  /etc/systemd/system/ai-defense-execution-timeout.timer
echo "SYSTEMD_VERIFY_EXIT=0"

echo
echo "===== 5. UNIT FILE METADATA ====="
stat -c '%A %U:%G %n' \
  /etc/systemd/system/ai-defense-execution-timeout.service \
  /etc/systemd/system/ai-defense-execution-timeout.timer

echo
echo "===== 6. TIMER ACTIVATION STATE ====="
systemctl is-enabled ai-defense-execution-timeout.timer 2>/dev/null || true
systemctl is-active ai-defense-execution-timeout.timer 2>/dev/null || true

echo
echo "===== 7. API SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
```

Creating the two files and the static check passed, and the timer remains `disabled` and `inactive`.

## 4.2 Checking as the Service User

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1
set -eu

echo "===== 1. IMPORT PREFLIGHT AS ai-defense ====="
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.cli.execution_timeout_monitor import (
    CLAIMED_TIMEOUT_SECONDS,
    EXECUTING_TIMEOUT_SECONDS,
    run_monitor,
)
print("CLI_IMPORT=OK")
print("CLAIMED_TIMEOUT_SECONDS=", CLAIMED_TIMEOUT_SECONDS)
print("EXECUTING_TIMEOUT_SECONDS=", EXECUTING_TIMEOUT_SECONDS)
print("MONITOR_FUNCTION_IMPORTED=YES")
PY

echo
echo "===== 2. PROJECT PATH ACCESS ====="
namei -l /opt/ai-defense-manager/venv/bin/python
namei -l /opt/ai-defense-manager/app/cli/execution_timeout_monitor.py

echo
echo "===== 3. DATABASE ACCESS METADATA ====="
stat -c '%A %U:%G %n' \
  /opt/ai-defense-manager/data \
  /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== 4. ai-defense DATABASE PERMISSIONS ====="
runuser -u ai-defense -- test -r \
  /opt/ai-defense-manager/data/ai-defense.db \
  && echo "DB_READ_ACCESS=OK" \
  || echo "DB_READ_ACCESS=FAILED"

runuser -u ai-defense -- test -w \
  /opt/ai-defense-manager/data \
  && echo "DB_DIRECTORY_WRITE_ACCESS=OK" \
  || echo "DB_DIRECTORY_WRITE_ACCESS=FAILED"

echo
echo "===== 5. SYSTEMD SECURITY ANALYSIS ====="
systemd-analyze security ai-defense-execution-timeout.service --no-pager || true

echo
echo "===== 6. TIMER STILL DISABLED ====="
systemctl is-enabled ai-defense-execution-timeout.timer 2>/dev/null || true
systemctl is-active ai-defense-execution-timeout.timer 2>/dev/null || true

echo
echo "===== 7. API SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
```

| Item | Result |
|---|---|
| Importing the CLI as `ai-defense` | succeeded |
| Timeout settings | 300 and 600 seconds |
| Reading the DB, writing to the DB directory | possible |
| systemd security assessment | Exposure 4.3 (OK) |

## 4.3 Enabling the Timer

Once the timer is enabled, the watch CLI checks the production DB on a schedule, and if any execution has passed its deadline, moves its state and keeps an audit log. The first watch may run right away at startup.

> **Run on: VM 230**

```bash
set -eu

echo "===== 1. RELOAD SYSTEMD UNIT DEFINITIONS ====="
systemctl daemon-reload
echo "DAEMON_RELOAD=OK"

echo
echo "===== 2. ENABLE AND START ONLY THE TIMEOUT TIMER ====="
systemctl enable --now ai-defense-execution-timeout.timer
echo "TIMER_ENABLE_START=OK"

echo
echo "===== 3. TIMER STATE ====="
systemctl show ai-defense-execution-timeout.timer \
  -p LoadState -p UnitFileState -p ActiveState -p SubState \
  -p NextElapseUSecMonotonic -p LastTriggerUSec

echo
echo "===== 4. MONITOR SERVICE STATE ====="
systemctl show ai-defense-execution-timeout.service \
  -p LoadState -p ActiveState -p SubState \
  -p Result -p ExecMainCode -p ExecMainStatus \
  -p ExecMainStartTimestamp -p ExecMainExitTimestamp

echo
echo "===== 5. MONITOR SERVICE RECENT LOG ====="
journalctl -u ai-defense-execution-timeout.service \
  -n 20 --no-pager

echo
echo "===== 6. API SERVICE STATE (MUST REMAIN UNCHANGED) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
```

> **Run on: VM 230**

```bash
echo "===== 1. MONITOR SERVICE STATUS ====="
systemctl status ai-defense-execution-timeout.service --no-pager -l

echo
echo "===== 2. MONITOR PROCESS ====="
pgrep -a -u ai-defense -f 'execution_timeout_monitor' || true

echo
echo "===== 3. MONITOR JOURNAL ====="
journalctl -u ai-defense-execution-timeout.service \
  --since "10 minutes ago" --no-pager -o short-iso

echo
echo "===== 4. TIMER STATUS ====="
systemctl status ai-defense-execution-timeout.timer --no-pager -l

echo
echo "===== 5. API SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
```

> **Run on: VM 230**

```bash
echo "===== 1. TIMEOUT TIMER SCHEDULE ====="
systemctl list-timers --all --no-pager | grep -E 'NEXT|ai-defense-execution-timeout'

echo
echo "===== 2. TIMER PROPERTIES ====="
systemctl show ai-defense-execution-timeout.timer \
  -p ActiveState -p UnitFileState \
  -p LastTriggerUSec -p NextElapseUSecRealtime

echo
echo "===== 3. LAST MONITOR RESULT ====="
systemctl show ai-defense-execution-timeout.service \
  -p ActiveState -p Result -p ExecMainStatus \
  -p ExecMainStartTimestamp -p ExecMainExitTimestamp

echo
echo "===== 4. API SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
```

| Item checked | Result |
|---|---|
| Timer | `active`, `enabled`, every 60 seconds |
| Watch service | `Result=success`, exit code `0` |
| Result of the first watch | 0 `timed_out`, 0 `recovery_required` |
| API service | `active (running)`, PID 62629, 0 restarts |

# Closing Notes

In Part 83 we made execution timeouts be watched automatically every 60 seconds.

| Item | Result |
|---|---|
| Watch CLI | `app/cli/execution_timeout_monitor.py` (prints only counts) |
| systemd | `ai-defense-execution-timeout.service` and `.timer` (every 60 seconds as `ai-defense`) |
| Tests | all 207 passed |
| First watch | 0 executions moved |

In the next part, Part 84, we investigate the FSS verification failures found while checking how DB migrations are built and the backups.
