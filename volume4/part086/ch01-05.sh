# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 1: Building the Monitoring Components
# Section: 1.2 Building the Monitoring Service
# Run on: VM 230
# Script 5 of chapter 1 in this part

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
