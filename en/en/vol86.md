---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 86: Monitoring Ollama and the Relay"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 86 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 85 we built `/ready`, which reports whether the DB is ready for use. However, if Ollama or the Wazuh Relay is down, the API itself may return `200` while analysis and fetching events are impossible. Here we build a mechanism to monitor the external services.

| Item | Details |
|---|---|
| What is monitored | the SQLite DB, Ollama (`192.168.0.180:11434`) and the Wazuh Relay (`192.168.0.220:8765`) |
| How it is checked | Ollama with the model list API (`/api/tags`, no inference); the Relay with an authenticated alert fetch (at most 1) |
| API | `/dependencies` (requires the `read` scope); destination IPs and credentials are not returned |
| Scheduled runs | a dedicated CLI and a systemd timer (every 5 minutes, as the `ai-defense` user) |

The existing analysis, approval and execution processing and the existing timers are not changed.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root. If the prompt has become `aidefense@...`, go back to root)

# Chapter 1: Building the Monitoring Components

## 1.1 How Connections Currently Work

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== EXTERNAL DEPENDENCY REFERENCES ====="
grep -RInE \
  'ollama|wazuh|httpx|requests\.|aiohttp|base_url|timeout|connect_timeout|read_timeout' \
  app \
  --include='*.py' \
  --exclude-dir='__pycache__' \
  | grep -E 'ollama|wazuh|httpx|requests\.|aiohttp|base_url|timeout' \
  | grep -Eiv 'token|secret|password|api_key|authorization|bearer' \
  | head -55

echo
echo "===== DEPENDENCY-RELATED MODULES ====="
find app -maxdepth 3 -type f -name '*.py' \
  | grep -Ei 'ollama|wazuh|config|readiness|analysis' \
  | sort

echo
echo "===== INSPECTION COMPLETE ====="
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY CONFIGURATION ====="
sed -n '1,100p' app/core/config.py

echo
echo "===== OLLAMA REQUEST IMPLEMENTATION ====="
sed -n '75,145p' app/services/ai_analysis.py

echo
echo "===== WAZUH RELAY REQUEST IMPLEMENTATION ====="
sed -n '125,205p' app/services/wazuh_relay.py

echo
echo "===== WAZUH API ERROR HANDLING ====="
sed -n '1,90p' app/api/wazuh.py

echo
echo "===== EXISTING HEALTH / READINESS ====="
sed -n '1,180p' app/services/readiness.py
grep -n -A25 -B5 'def health\\|def ready\\|@app.get("/health")\\|@app.get("/ready")' app/main.py

echo
echo "===== DEPENDENCY SOURCE INSPECTION COMPLETE ====="
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== READINESS TESTS ====="
sed -n '1,240p' tests/test_readiness.py

echo
echo "===== API AUTHENTICATION ====="
sed -n '1,220p' app/core/api_auth.py

echo
echo "===== HEALTH AND READINESS ROUTES ====="
grep -n -A35 -B8 'health\|ready' app/main.py

echo
echo "===== CONFIGURATION TEST REFERENCES ====="
grep -R -n -E 'Settings|ollama_base_url|wazuh_relay_base_url|timeout_seconds' tests | head -70

echo
echo "===== HTTPX AND ASYNC TEST PATTERNS ====="
grep -R -n -E 'AsyncClient|MockTransport|respx|monkeypatch|AsyncMock' tests | head -90

echo
echo "===== DEPENDENCY MONITOR INSPECTION COMPLETE ====="
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== MAIN IMPORTS AND APP SETUP ====="
sed -n '1,135p' app/main.py

echo
echo "===== EXISTING ASYNC SERVICE TEST STYLE ====="
sed -n '1,115p' tests/test_log_analysis_agent.py

echo
echo "===== EXISTING API TEST STYLE ====="
sed -n '1,115p' tests/test_wazuh_api_edges.py

echo
echo "===== HTTPX VERSION ====="
./venv/bin/python -c 'import httpx; print(httpx.__version__)'

echo
echo "===== MONITOR IMPLEMENTATION PRECHECK COMPLETE ====="
```

Authentication is already in place with the existing Bearer tokens and scopes, so the monitoring API also uses the `read` scope. `/health` (alive?) and `/ready` (DB readable?) stay as they are, and `/dependencies` returns the DB, Ollama and the Relay together.

## 1.2 Building the Monitoring Service

We create the new `app/services/dependency_monitor.py` and its tests. The tests replace HTTP communication with stand-ins and do not connect to the real external services.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

# 1. External dependency service monitoring
cat > app/services/dependency_monitor.py <<'PY'
import asyncio
import sqlite3
import time
from pathlib import Path

import httpx

from app.core.config import settings
from app.services.readiness import check_database_readiness


def _result(status: str, code: str, started: float) -> dict:
    return {
        "status": status,
        "code": code,
        "latency_ms": round((time.monotonic() - started) * 1000),
    }


async def check_ollama() -> dict:
    started = time.monotonic()
    try:
        url = f"{str(settings.ollama_base_url).rstrip('/')}/api/tags"
        async with httpx.AsyncClient(timeout=3.0) as client:
            response = await client.get(url)
            response.raise_for_status()
            payload = response.json()

        if not isinstance(payload.get("models"), list):
            return _result("unavailable", "invalid_response", started)
        return _result("ok", "reachable", started)

    except httpx.TimeoutException:
        return _result("unavailable", "timeout", started)
    except httpx.HTTPStatusError:
        return _result("unavailable", "http_error", started)
    except httpx.HTTPError:
        return _result("unavailable", "connection_error", started)
    except (ValueError, TypeError, AttributeError):
        return _result("unavailable", "invalid_response", started)


async def check_wazuh_relay() -> dict:
    started = time.monotonic()
    ca_file = Path(settings.wazuh_relay_ca_file)
    token_file = Path(settings.wazuh_relay_token_file)

    if not ca_file.is_file() or not token_file.is_file():
        return _result("unavailable", "credentials_unavailable", started)

    try:
        token = token_file.read_text(encoding="utf-8").strip()
    except OSError:
        return _result("unavailable", "credentials_unavailable", started)

    if not token or len(token) > 512:
        return _result("unavailable", "credentials_invalid", started)

    try:
        url = f"{str(settings.wazuh_relay_base_url).rstrip('/')}/v1/alerts"
        async with httpx.AsyncClient(
            verify=str(ca_file),
            timeout=3.0,
            follow_redirects=False,
        ) as client:
            response = await client.get(
                url,
                params={"limit": 1, "since_minutes": 1},
                headers={"Authorization": f"Bearer {token}"},
            )
            response.raise_for_status()
            payload = response.json()

        if not isinstance(payload, dict) or not isinstance(
            payload.get("alerts"), list
        ):
            return _result("unavailable", "invalid_response", started)
        if len(payload["alerts"]) > 1:
            return _result("unavailable", "invalid_response", started)
        return _result("ok", "reachable", started)

    except httpx.TimeoutException:
        return _result("unavailable", "timeout", started)
    except httpx.HTTPStatusError:
        return _result("unavailable", "http_error", started)
    except httpx.HTTPError:
        return _result("unavailable", "connection_or_tls_error", started)
    except (OSError, ValueError, TypeError, AttributeError):
        return _result("unavailable", "invalid_response", started)


async def get_dependency_status() -> dict:
    started = time.monotonic()

    try:
        db_ready = await asyncio.to_thread(check_database_readiness)
    except (sqlite3.Error, OSError):
        db_ready = False

    database = _result(
        "ok" if db_ready else "unavailable",
        "ready" if db_ready else "not_ready",
        started,
    )

    ollama, wazuh = await asyncio.gather(
        check_ollama(),
        check_wazuh_relay(),
    )

    dependencies = {
        "database": database,
        "ollama": ollama,
        "wazuh_relay": wazuh,
    }
    overall = (
        "ok"
        if all(item["status"] == "ok" for item in dependencies.values())
        else "degraded"
    )

    return {
        "status": overall,
        "dependencies": dependencies,
    }
PY

# 2. Authenticated monitoring API
cat > app/api/dependencies.py <<'PY'
from fastapi import APIRouter, Depends

from app.core.api_auth import require_scope
from app.services.dependency_monitor import get_dependency_status

router = APIRouter(tags=["Dependencies"])


@router.get(
    "/dependencies",
    dependencies=[Depends(require_scope("read"))],
)
async def dependency_status() -> dict:
    return await get_dependency_status()
PY

# 3. Router registration
if ! grep -q 'from app.api.dependencies import router as dependencies_router' app/main.py; then
    sed -i '/from app.api.recovery import router as recovery_router/a from app.api.dependencies import router as dependencies_router' app/main.py
fi

if ! grep -q 'app.include_router(dependencies_router)' app/main.py; then
    sed -i '/app.include_router(recovery_router)/a app.include_router(dependencies_router)' app/main.py
fi

# 4. Unit tests (no external communication, no production DB access)
cat > tests/test_dependency_monitor.py <<'PY'
import unittest
from unittest.mock import AsyncMock, patch

from app.services.dependency_monitor import get_dependency_status


class TestDependencyMonitor(unittest.IsolatedAsyncioTestCase):
    async def test_all_dependencies_healthy(self):
        healthy = {
            "status": "ok",
            "code": "reachable",
            "latency_ms": 1,
        }
        with (
            patch(
                "app.services.dependency_monitor.check_database_readiness",
                return_value=True,
            ),
            patch(
                "app.services.dependency_monitor.check_ollama",
                new=AsyncMock(return_value=healthy),
            ),
            patch(
                "app.services.dependency_monitor.check_wazuh_relay",
                new=AsyncMock(return_value=healthy),
            ),
        ):
            result = await get_dependency_status()

        self.assertEqual(result["status"], "ok")
        self.assertEqual(
            set(result["dependencies"]),
            {"database", "ollama", "wazuh_relay"},
        )

    async def test_external_failure_degrades_status(self):
        healthy = {"status": "ok", "code": "reachable", "latency_ms": 1}
        failed = {
            "status": "unavailable",
            "code": "timeout",
            "latency_ms": 3000,
        }
        with (
            patch(
                "app.services.dependency_monitor.check_database_readiness",
                return_value=True,
            ),
            patch(
                "app.services.dependency_monitor.check_ollama",
                new=AsyncMock(return_value=failed),
            ),
            patch(
                "app.services.dependency_monitor.check_wazuh_relay",
                new=AsyncMock(return_value=healthy),
            ),
        ):
            result = await get_dependency_status()

        self.assertEqual(result["status"], "degraded")
        self.assertEqual(
            result["dependencies"]["ollama"]["code"],
            "timeout",
        )

    async def test_database_failure_degrades_status(self):
        healthy = {"status": "ok", "code": "reachable", "latency_ms": 1}
        with (
            patch(
                "app.services.dependency_monitor.check_database_readiness",
                return_value=False,
            ),
            patch(
                "app.services.dependency_monitor.check_ollama",
                new=AsyncMock(return_value=healthy),
            ),
            patch(
                "app.services.dependency_monitor.check_wazuh_relay",
                new=AsyncMock(return_value=healthy),
            ),
        ):
            result = await get_dependency_status()

        self.assertEqual(result["status"], "degraded")
        self.assertEqual(
            result["dependencies"]["database"]["code"],
            "not_ready",
        )


if __name__ == "__main__":
    unittest.main()
PY

# 5. Run the tests
./venv/bin/python -m unittest tests.test_dependency_monitor tests.test_readiness -v
```

The 6 basic tests (`ok` if everything is normal, `degraded` on an Ollama timeout or a DB problem, and so on) passed.

## 1.3 Building the Monitoring API

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY ROUTER REGISTRATION ====="
grep -n 'dependencies_router\|include_router' app/main.py

echo
echo "===== DEPENDENCY API AUTH TESTS ====="
./venv/bin/python - <<'PY'
import unittest
from unittest.mock import AsyncMock, patch
from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)

healthy = {
    "status": "ok",
    "dependencies": {
        "database": {"status": "ok", "code": "ready", "latency_ms": 1},
        "ollama": {"status": "ok", "code": "reachable", "latency_ms": 2},
        "wazuh_relay": {"status": "ok", "code": "reachable", "latency_ms": 3},
    },
}

suite = unittest.TestSuite()

class DependencyAPITests(unittest.TestCase):
    def test_missing_token_is_rejected(self):
        response = client.get("/dependencies")
        self.assertEqual(response.status_code, 401)

    def test_read_scope_is_required(self):
        with patch("app.core.api_auth.verify_token", return_value=False):
            response = client.get(
                "/dependencies",
                headers={"Authorization": "Bearer test-token"},
            )
        self.assertEqual(response.status_code, 401)

    def test_valid_read_token_returns_status(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.dependencies.get_dependency_status",
                new=AsyncMock(return_value=healthy),
            ),
        ):
            response = client.get(
                "/dependencies",
                headers={"Authorization": "Bearer test-token"},
            )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["status"], "ok")
        self.assertNotIn("token", response.text.lower())
        self.assertNotIn("credential", response.text.lower())

    def test_no_external_details_are_exposed_on_failure(self):
        degraded = {
            "status": "degraded",
            "dependencies": {
                "database": {"status": "ok", "code": "ready", "latency_ms": 1},
                "ollama": {"status": "unavailable", "code": "timeout", "latency_ms": 3000},
                "wazuh_relay": {"status": "unavailable", "code": "connection_or_tls_error", "latency_ms": 5},
            },
        }
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.dependencies.get_dependency_status",
                new=AsyncMock(return_value=degraded),
            ),
        ):
            response = client.get(
                "/dependencies",
                headers={"Authorization": "Bearer test-token"},
            )
        self.assertEqual(response.status_code, 200)
        self.assertNotIn("192.168.", response.text)
        self.assertNotIn("Bearer", response.text)

suite.addTests(unittest.defaultTestLoader.loadTestsFromTestCase(DependencyAPITests))
result = unittest.TextTestRunner(verbosity=2).run(suite)
raise SystemExit(not result.wasSuccessful())
PY

echo
echo "===== EXISTING API REGRESSION TESTS ====="
./venv/bin/python -m unittest \
  tests.test_wazuh_api_edges \
  tests.test_security_analysis_api \
  tests.test_api_tokens \
  -v
```

The 4 authentication tests for the monitoring API and the 35 existing API tests passed. `/dependencies` requires the `read` scope; no authentication or an invalid token gives `401`. The response contains no destination IPs, Bearer tokens or credentials.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== FULL TEST SUITE ====="
./venv/bin/python -m unittest discover -s tests -v 2>&1 | tail -45
TEST_RC=${PIPESTATUS[0]}
echo "FULL_TEST_EXIT_CODE=$TEST_RC"

echo
echo "===== PYTHON SYNTAX CHECK ====="
./venv/bin/python -m py_compile \
  app/services/dependency_monitor.py \
  app/api/dependencies.py \
  app/main.py \
  tests/test_dependency_monitor.py
SYNTAX_RC=$?
echo "SYNTAX_EXIT_CODE=$SYNTAX_RC"

echo
echo "===== CHANGE SUMMARY ====="
git status --short 2>/dev/null || true
git diff --stat 2>/dev/null || true

echo
echo "===== MONITOR ROUTE AND CHECKS ====="
grep -n -E 'dependencies|check_ollama|check_wazuh_relay|check_database_readiness|timeout=' \
  app/api/dependencies.py app/services/dependency_monitor.py

echo
echo "===== FINAL CHECK ====="
if [ "$TEST_RC" -eq 0 ] && [ "$SYNTAX_RC" -eq 0 ]; then
  echo "RESULT=PASS"
else
  echo "RESULT=FAIL"
fi
```

All 213 passed.

## 1.4 Checking with Real Connections

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

./venv/bin/python - <<'PY'
import asyncio
from app.services.dependency_monitor import get_dependency_status

async def main():
    result = await get_dependency_status()
    print("===== LIVE DEPENDENCY STATUS =====")
    print("OVERALL:", result["status"])
    for name, item in result["dependencies"].items():
        print(
            f"{name}: status={item['status']} "
            f"code={item['code']} "
            f"latency_ms={item['latency_ms']}"
        )
    print("===== LIVE CHECK COMPLETE =====")

asyncio.run(main())
PY
```

| Monitored | State | Response time |
|---|---|---:|
| SQLite DB | normal | 5 ms |
| Ollama | normal | 141 ms |
| Wazuh Relay | normal | 431 ms |

# Chapter 2: The Scheduled CLI and Timer

## 2.1 Not Adding It to an Existing Timer

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== EXISTING CLI MODULES ====="
find app/cli -maxdepth 1 -type f -printf '%f\n' | sort

echo
echo "===== PROJECT SYSTEMD UNITS ====="
systemctl list-unit-files --no-legend \
  | grep -E 'ai-defense-(manager|execution-timeout)' || true

echo
echo "===== EXECUTION TIMEOUT TIMER ====="
systemctl cat ai-defense-execution-timeout.timer 2>/dev/null || true

echo
echo "===== EXECUTION TIMEOUT SERVICE ====="
systemctl cat ai-defense-execution-timeout.service 2>/dev/null || true

echo
echo "===== CLI ENTRY POINT CONFIGURATION ====="
grep -R -n -E 'entry_points|console_scripts|aidm-' pyproject.toml setup.cfg setup.py 2>/dev/null || true

echo
echo "===== LOGGING CONFIGURATION REFERENCES ====="
grep -R -n -E 'logging|getLogger|journald|JournalHandler' app | head -60

echo
echo "===== SCHEDULING INSPECTION COMPLETE ====="
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== EXISTING TIMEOUT MONITOR ====="
sed -n '1,240p' app/cli/execution_timeout_monitor.py

echo
echo "===== DEPENDENCY MONITOR ====="
sed -n '1,220p' app/services/dependency_monitor.py

echo
echo "===== DATABASE / LOGGING REFERENCES ====="
grep -R -n -E 'sqlite3.connect|DB_PATH|logging.basicConfig|logger\.|getLogger|print\(' \
  app/cli app/services | head -100

echo
echo "===== SERVICE EXECUTION IDENTITY ====="
systemctl show ai-defense-manager.service \
  -p User -p Group -p ProtectSystem -p ReadWritePaths \
  -p PrivateNetwork -p NoNewPrivileges

echo
echo "===== TIMER LAST / NEXT RUN ====="
systemctl list-timers ai-defense-execution-timeout.timer --no-pager

echo
echo "===== MONITOR DESIGN INSPECTION COMPLETE ====="
```

The service of the existing `ai-defense-execution-timeout.timer` (Part 83) has `PrivateNetwork=yes`, so it is not suitable for monitoring that connects externally. We use an independent CLI and a dedicated timer. Results go to the systemd journal; nothing is written to the DB and no new credentials are issued.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== CREDENTIAL PATH PERMISSIONS ====="
for p in \
  /etc/ai-defense-manager \
  /etc/ai-defense-manager/credentials \
  /etc/ai-defense-manager/credentials/relay-ca.crt \
  /etc/ai-defense-manager/credentials/relay-api.token
do
  if [ -e "$p" ]; then
    stat -c '%A %a %U:%G %n' "$p"
  else
    echo "MISSING: $p"
  fi
done

echo
echo "===== AI-DEFENSE USER READ ACCESS ====="
for p in \
  /etc/ai-defense-manager/credentials/relay-ca.crt \
  /etc/ai-defense-manager/credentials/relay-api.token
do
  if [ -r "$p" ] && runuser -u ai-defense -- test -r "$p"; then
    echo "READABLE_BY_SERVICE_USER: $(basename "$p")"
  else
    echo "NOT_READABLE_BY_SERVICE_USER: $(basename "$p")"
  fi
done

echo
echo "===== CONFIG FIELD DEFINITIONS ====="
grep -n -E 'ollama_base_url|wazuh_relay_base_url|wazuh_relay_ca_file|wazuh_relay_token_file' \
  app/core/config.py

echo
echo "===== SERVICE USER GROUPS ====="
id ai-defense

echo
echo "===== ACCESS CHECK COMPLETE ====="
```

We confirmed that the `ai-defense` user can read the Relay's CA certificate and token (`root:ai-defense`, `640`).

## 2.2 Building the CLI

> **Run on: VM 230**

```bash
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
```

The 4 CLI tests passed. If everything is normal the exit code is `0`; if anything is abnormal, the result is invalid or an exception occurs, it is `1`, and even on exceptions no internal information or credentials are printed.

## 2.3 Creating the Service and Timer

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== MANAGER SERVICE SECURITY ====="
systemctl cat ai-defense-manager.service | grep -E \
  '^(User|Group|WorkingDirectory|ExecStart|UMask|NoNewPrivileges|PrivateTmp|PrivateDevices|PrivateNetwork|ProtectSystem|ProtectHome|ProtectKernel|ProtectControlGroups|LockPersonality|MemoryDenyWriteExecute|RestrictSUIDSGID|CapabilityBoundingSet|ReadWritePaths)='

echo
echo "===== EXECUTION MONITOR SECURITY ====="
systemctl cat ai-defense-execution-timeout.service | grep -E \
  '^(User|Group|WorkingDirectory|ExecStart|UMask|NoNewPrivileges|PrivateTmp|PrivateDevices|PrivateNetwork|ProtectSystem|ProtectHome|ProtectKernel|ProtectControlGroups|LockPersonality|MemoryDenyWriteExecute|RestrictSUIDSGID|CapabilityBoundingSet|ReadWritePaths)='

echo
echo "===== CLI FILE OWNERSHIP ====="
stat -c '%A %U:%G %n' \
  app/cli/dependency_monitor.py \
  app/services/dependency_monitor.py

echo
echo "===== SERVICE USER PROJECT ACCESS ====="
sudo -u ai-defense test -r app/cli/dependency_monitor.py \
  && echo "CLI_READABLE=YES" || echo "CLI_READABLE=NO"
sudo -u ai-defense test -r app/services/dependency_monitor.py \
  && echo "SERVICE_READABLE=YES" || echo "SERVICE_READABLE=NO"

echo
echo "===== SYSTEMD UNIT NAME AVAILABILITY ====="
for unit in ai-defense-dependency-monitor.service ai-defense-dependency-monitor.timer; do
  if systemctl cat "$unit" >/dev/null 2>&1; then
    echo "$unit: EXISTS"
  else
    echo "$unit: NOT_FOUND"
  fi
done

echo
echo "===== UNIT DESIGN CHECK COMPLETE ====="
```

> **Run on: VM 230**

```bash
set -e

cat > /etc/systemd/system/ai-defense-dependency-monitor.service <<'EOF'
[Unit]
Description=AI Defense External Dependency Monitor
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
User=ai-defense
Group=ai-defense
WorkingDirectory=/opt/ai-defense-manager
ExecStart=/opt/ai-defense-manager/venv/bin/python -m app.cli.dependency_monitor
TimeoutStartSec=30s
UMask=0077

NoNewPrivileges=yes
PrivateTmp=yes
PrivateDevices=yes
ProtectSystem=strict
ProtectHome=yes
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes
LockPersonality=yes
MemoryDenyWriteExecute=yes
RestrictSUIDSGID=yes
CapabilityBoundingSet=
EOF

cat > /etc/systemd/system/ai-defense-dependency-monitor.timer <<'EOF'
[Unit]
Description=Run AI Defense External Dependency Monitor Every 5 Minutes

[Timer]
OnBootSec=3min
OnUnitActiveSec=5min
AccuracySec=30s
Unit=ai-defense-dependency-monitor.service

[Install]
WantedBy=timers.target
EOF

echo "===== CREATED UNIT FILES ====="
systemd-analyze verify \
  /etc/systemd/system/ai-defense-dependency-monitor.service \
  /etc/systemd/system/ai-defense-dependency-monitor.timer

echo
echo "===== SERVICE UNIT ====="
sed -n '1,100p' /etc/systemd/system/ai-defense-dependency-monitor.service

echo
echo "===== TIMER UNIT ====="
sed -n '1,80p' /etc/systemd/system/ai-defense-dependency-monitor.timer

echo
echo "===== UNIT FILE PERMISSIONS ====="
stat -c '%A %U:%G %n' \
  /etc/systemd/system/ai-defense-dependency-monitor.service \
  /etc/systemd/system/ai-defense-dependency-monitor.timer

echo
echo "UNIT_CREATION=COMPLETE"
echo "SYSTEMD_RELOAD=NOT_PERFORMED"
echo "TIMER_ENABLE=NOT_PERFORMED"
echo "SERVICE_START=NOT_PERFORMED"
```

We created `ai-defense-dependency-monitor.service` (oneshot) and `ai-defense-dependency-monitor.timer` (every 5 minutes), and confirmed with `systemd-analyze verify` that there are no errors.

## 2.4 Enabling the Timer

> **Run on: VM 230**

```bash
set -e

echo "===== RELOAD SYSTEMD CONFIGURATION ====="
systemctl daemon-reload

echo
echo "===== ENABLE DEPENDENCY MONITOR TIMER ====="
systemctl enable --now ai-defense-dependency-monitor.timer

echo
echo "===== TIMER STATUS ====="
systemctl status ai-defense-dependency-monitor.timer --no-pager -l | head -18

echo
echo "===== NEXT SCHEDULE ====="
systemctl list-timers ai-defense-dependency-monitor.timer --no-pager

echo
echo "===== SERVICE STATUS ====="
systemctl show ai-defense-dependency-monitor.service \
  -p LoadState -p ActiveState -p SubState -p Result

echo
echo "===== EXISTING MONITORS UNCHANGED ====="
systemctl is-active ai-defense-execution-timeout.timer
systemctl is-active ai-defense-fss-verify.timer

echo
echo "===== TIMER ACTIVATION COMPLETE ====="
```

> **Run on: VM 230**

```bash
sleep 3

echo "===== DEPENDENCY MONITOR SERVICE ====="
systemctl show ai-defense-dependency-monitor.service \
  -p ActiveState -p SubState -p Result -p ExecMainCode -p ExecMainStatus

echo
echo "===== DEPENDENCY MONITOR LOG ====="
journalctl -u ai-defense-dependency-monitor.service \
  -n 15 --no-pager -o cat \
  | grep -E 'DEPENDENCY_MONITOR=|DATABASE:|OLLAMA:|WAZUH_RELAY:|ERROR_TYPE=' \
  | tail -10

echo
echo "===== TIMER NEXT RUN ====="
systemctl list-timers ai-defense-dependency-monitor.timer --no-pager

echo
echo "===== EXISTING MONITORS ====="
systemctl is-active ai-defense-execution-timeout.timer
systemctl is-active ai-defense-fss-verify.timer
```

In the first run, Ollama and the Relay were normal, but **only the DB became `not_ready`**. It was normal when run as root, so it is not a problem with the DB itself.

# Chapter 3: Fixing the Failure in Monitoring the DB

## 3.1 Investigating the Cause

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== DATABASE PATH PERMISSIONS ====="
namei -l /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== DATABASE FILE METADATA ====="
stat -c '%A %U:%G %s bytes %n' \
  /opt/ai-defense-manager/data \
  /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== READINESS AS ROOT ====="
./venv/bin/python - <<'PY'
from app.services.readiness import check_database_readiness
print("ROOT_READINESS:", check_database_readiness())
PY

echo
echo "===== READINESS AS AI-DEFENSE USER ====="
sudo -u ai-defense /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.services.readiness import check_database_readiness
print("SERVICE_USER_READINESS:", check_database_readiness())
PY

echo
echo "===== SQLITE READ-ONLY ACCESS AS AI-DEFENSE ====="
sudo -u ai-defense /opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path
from app.services.analysis_history import DB_PATH

uri = DB_PATH.resolve().as_uri() + "?mode=ro"
try:
    conn = sqlite3.connect(uri, uri=True, timeout=2.0)
    conn.execute("PRAGMA query_only=ON")
    names = {
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }
    print("SQLITE_READ_ONLY_ACCESS: OK")
    print("REQUIRED_TABLES_PRESENT:", len(names))
    conn.close()
except Exception as exc:
    print("SQLITE_READ_ONLY_ACCESS: FAILED")
    print("ERROR_TYPE:", type(exc).__name__)
PY

echo
echo "===== READINESS SOURCE ====="
sed -n '1,100p' app/services/readiness.py
```

> **Run on: VM 230**

```bash
echo "===== DEPENDENCY SERVICE EFFECTIVE SANDBOX ====="
systemctl show ai-defense-dependency-monitor.service \
  -p User -p Group -p ProtectSystem -p ProtectHome \
  -p PrivateTmp -p PrivateDevices -p PrivateNetwork \
  -p ProtectKernelTunables -p ProtectKernelModules \
  -p ProtectControlGroups -p ReadOnlyPaths -p ReadWritePaths \
  -p InaccessiblePaths -p BindReadOnlyPaths

echo
echo "===== MANAGER SERVICE EFFECTIVE SANDBOX ====="
systemctl show ai-defense-manager.service \
  -p User -p Group -p ProtectSystem -p ProtectHome \
  -p PrivateTmp -p PrivateDevices -p PrivateNetwork \
  -p ReadOnlyPaths -p ReadWritePaths \
  -p InaccessiblePaths -p BindReadOnlyPaths

echo
echo "===== DEPENDENCY SERVICE RECENT JOURNAL ====="
journalctl -u ai-defense-dependency-monitor.service \
  -n 30 --no-pager -o short-iso \
  | grep -Ei 'starting|started|finished|failed|denied|error|DEPENDENCY_MONITOR|DATABASE:'

echo
echo "===== DATABASE SIDE FILES ====="
find /opt/ai-defense-manager/data -maxdepth 1 -type f \
  -printf '%f %s bytes %m %u:%g\n' | sort

echo
echo "===== SYSTEMD SANDBOX COMPARISON COMPLETE ====="
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== SQLITE VERSION ====="
./venv/bin/python -c 'import sqlite3; print(sqlite3.sqlite_version)'

echo
echo "===== SQLITE JOURNAL MODE ====="
./venv/bin/python - <<'PY'
import sqlite3
from app.services.analysis_history import DB_PATH

uri = DB_PATH.resolve().as_uri() + "?mode=ro"
conn = sqlite3.connect(uri, uri=True, timeout=2.0)
try:
    print("JOURNAL_MODE:", conn.execute("PRAGMA journal_mode").fetchone()[0])
    print("QUERY_ONLY:", conn.execute("PRAGMA query_only").fetchone()[0])
finally:
    conn.close()
PY

echo
echo "===== DATABASE AND WAL SIDECAR FILES ====="
find /opt/ai-defense-manager/data -maxdepth 1 \
  -type f -name 'ai-defense.db*' \
  -printf '%f size=%s mode=%m owner=%u:%g\n' | sort

echo
echo "===== DIRECTORY ACCESS ====="
sudo -u ai-defense test -r /opt/ai-defense-manager/data \
  && echo "DIRECTORY_READ=YES" || echo "DIRECTORY_READ=NO"
sudo -u ai-defense test -w /opt/ai-defense-manager/data \
  && echo "DIRECTORY_WRITE=YES" || echo "DIRECTORY_WRITE=NO"

echo
echo "===== SQLITE WAL INSPECTION COMPLETE ====="
```

The DB is in WAL mode and uses auxiliary files called `ai-defense.db-shm` and `ai-defense.db-wal`. The monitoring service has `ProtectSystem=strict`, which made the DB directory read-only, and `ReadWritePaths` was empty. SQLite could not create the auxiliary files and failed with `unable to open database file` at the stage of reading the table list.

> **Caution:** SQLite's `immutable=1` would allow reading, but it does not treat unapplied WAL data the same way as a normal connection, so the monitoring result could disagree with the actual DB. We do not adopt it. Also, SQLite may delete the auxiliary files when it closes the connection, so specifying `ReadWritePaths` for each file cannot be used either.

## 3.2 Checking with a Temporary Unit

`check_database_readiness()` restricts itself to read-only twice over, with SQLite `mode=ro` and `PRAGMA query_only=ON`. We check with a temporary unit in which the DB directory is writable (for the auxiliary files) and only the DB file itself is read-only.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== READ-ONLY DB / WRITABLE SIDECAR PROBE ====="

systemd-run --quiet --wait --pipe --collect \
  --unit=ai-defense-db-wal-probe \
  -p User=ai-defense \
  -p Group=ai-defense \
  -p WorkingDirectory=/opt/ai-defense-manager \
  -p ProtectSystem=strict \
  -p ProtectHome=yes \
  -p PrivateTmp=yes \
  -p PrivateDevices=yes \
  -p ProtectKernelTunables=yes \
  -p ProtectKernelModules=yes \
  -p ProtectControlGroups=yes \
  -p NoNewPrivileges=yes \
  -p CapabilityBoundingSet= \
  -p ReadWritePaths=/opt/ai-defense-manager/data \
  -p ReadOnlyPaths=/opt/ai-defense-manager/data/ai-defense.db \
  /opt/ai-defense-manager/venv/bin/python -c '
from app.services.readiness import check_database_readiness
from app.services.analysis_history import DB_PATH
print("DB_PATH:", DB_PATH)
print("READINESS:", check_database_readiness())
'

echo
echo "===== WAL PROBE COMPLETE ====="
```

It became `READINESS: True`.

> **Run on: VM 230**

```bash
echo "===== POST-PROBE DATABASE FILES ====="
find /opt/ai-defense-manager/data -maxdepth 1 \
  -type f -name 'ai-defense.db*' \
  -printf '%f size=%s mode=%m owner=%u:%g\n' | sort

echo
echo "===== DATABASE FILE METADATA ====="
stat -c 'size=%s mode=%a owner=%U:%G modified=%y path=%n' \
  /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== POST-PROBE CHECK COMPLETE ====="
```

The size (122,880 bytes), modification time, and owner and permissions (`ai-defense:ai-defense`, `600`) of the DB file itself were unchanged, and no auxiliary files were left behind.

## 3.3 Adding the Settings

We add the following two lines to the monitoring service as a drop-in. The existing service definition is not edited directly.

```ini
ReadWritePaths=/opt/ai-defense-manager/data
ReadOnlyPaths=/opt/ai-defense-manager/data/ai-defense.db
```

> **Run on: VM 230**

```bash
set -eu

DROPIN_DIR=/etc/systemd/system/ai-defense-dependency-monitor.service.d
DROPIN_FILE="$DROPIN_DIR/10-sqlite-wal.conf"

echo "===== APPLY DEPENDENCY MONITOR SANDBOX CONFIG ====="

if [ -e "$DROPIN_FILE" ]; then
    echo "ABORT: drop-in already exists; refusing to overwrite"
    exit 1
fi

install -d -m 755 "$DROPIN_DIR"

cat > "$DROPIN_FILE" <<'EOF'
[Service]
ReadWritePaths=/opt/ai-defense-manager/data
ReadOnlyPaths=/opt/ai-defense-manager/data/ai-defense.db
EOF

chmod 644 "$DROPIN_FILE"

systemctl daemon-reload

echo
echo "===== EFFECTIVE SANDBOX SETTINGS ====="
systemctl show ai-defense-dependency-monitor.service \
  -p ReadWritePaths -p ReadOnlyPaths -p ProtectSystem

echo
echo "===== DROP-IN CONTENT ====="
cat "$DROPIN_FILE"

echo
echo "===== TIMER STATUS ====="
systemctl is-active ai-defense-dependency-monitor.timer

echo
echo "===== CONFIGURATION APPLIED ====="
```

With `ProtectSystem=strict` kept, the DB directory now allows writes for the auxiliary files, and the DB file itself is read-only. The API service has not been restarted.

## 3.4 Checking the Next Scheduled Run

The failure of the run before the settings were applied stays on display, so we wait for the next scheduled run after applying them before checking (we do not run it by hand).

> **Run on: VM 230**

```bash
sleep 30

echo "===== POST-CHANGE MONITOR LOG ====="
journalctl -u ai-defense-dependency-monitor.service \
  --since "2026-11-27 11:57:40 UTC" \
  -n 15 --no-pager -o short-iso

echo
echo "===== EXECUTION STATUS ====="
systemctl show ai-defense-dependency-monitor.service \
  -p Result -p ExecMainStatus -p ActiveState

echo
echo "===== TIMER STATUS ====="
systemctl list-timers ai-defense-dependency-monitor.timer --no-pager
```

| Monitored | State | Response time |
|---|---|---:|
| SQLite DB | normal | 6 ms |
| Ollama | normal | 124 ms |
| Wazuh Relay | normal | 33 ms |

In the scheduled run at 12:01:29 UTC on 2026-11-27, all three became normal.

# Closing Notes

In Part 86 we built a mechanism to monitor the external services.

| Item | Result |
|---|---|
| Monitoring service and API | `dependency_monitor.py`, `/dependencies` (`read`) |
| Scheduled runs | `ai-defense-dependency-monitor.timer` (every 5 minutes, `ai-defense`) |
| Failure monitoring the DB | because of the WAL auxiliary files, a drop-in makes the DB directory writable and the DB file read-only |
| Tests | all 213 passed |
| Result | the DB, Ollama and the Relay are all normal |

In the next part, Part 87, we keep a history of the monitoring results and make it possible to detect consecutive failures and recoveries.
