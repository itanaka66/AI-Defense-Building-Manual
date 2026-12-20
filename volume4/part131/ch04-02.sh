# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 4: Fixing Dependency Monitoring Too
# Run on: VM 230
# Script 2 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add 2 relay error tests for dependency monitoring to the shadow
# Changes: only creates the shadow's tests/test_dependency_monitor_relay.py

cat > /var/tmp/ai-defense-manager-shadow/tests/test_dependency_monitor_relay.py <<'PY'
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

import httpx

from app.services import dependency_monitor


class TestDependencyMonitorRelay(unittest.IsolatedAsyncioTestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="dependency-monitor-relay-"
        )
        self.addCleanup(self.temp_dir.cleanup)

        root = Path(self.temp_dir.name)
        self.ca_file = root / "relay-ca.crt"
        self.token_file = root / "relay-api.token"
        self.ca_file.write_text("dummy CA", encoding="utf-8")
        self.token_file.write_text("test-token", encoding="utf-8")

        self.settings = SimpleNamespace(
            wazuh_relay_base_url=httpx.URL(
                "https://127.0.0.1:8765/"
            ),
            wazuh_relay_ca_file=str(self.ca_file),
            wazuh_relay_token_file=str(self.token_file),
        )

        self.settings_patch = patch.object(
            dependency_monitor,
            "settings",
            self.settings,
        )
        self.settings_patch.start()
        self.addCleanup(self.settings_patch.stop)

    async def test_http_url_is_rejected_before_client_creation(self):
        self.settings.wazuh_relay_base_url = httpx.URL(
            "http://127.0.0.1:8765/"
        )

        with patch.object(
            dependency_monitor.httpx,
            "AsyncClient",
        ) as mock_client:
            result = await dependency_monitor.check_wazuh_relay()

        self.assertEqual(result["status"], "unavailable")
        self.assertEqual(result["code"], "insecure_url")
        mock_client.assert_not_called()

    async def test_invalid_utf8_token_returns_credentials_unavailable(self):
        self.token_file.write_bytes(b"\xff\xfe")

        with patch.object(
            dependency_monitor.httpx,
            "AsyncClient",
        ) as mock_client:
            result = await dependency_monitor.check_wazuh_relay()

        self.assertEqual(result["status"], "unavailable")
        self.assertEqual(result["code"], "credentials_unavailable")
        mock_client.assert_not_called()


if __name__ == "__main__":
    unittest.main()
PY
