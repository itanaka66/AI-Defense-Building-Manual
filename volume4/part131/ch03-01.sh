# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 3: Tests for the Relay Communication
# Section: 3.1 Creating the Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create new independent tests for Wazuh relay HTTP processing
# Changes: only creates the shadow's tests/test_wazuh_relay_http.py
# Note: uses only dummy credentials in a temporary directory and MockTransport

cat > /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py <<'PY'
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

import httpx

from app.services import wazuh_relay


_REAL_ASYNC_CLIENT = httpx.AsyncClient


class TestWazuhRelayHTTP(unittest.IsolatedAsyncioTestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="wazuh-relay-http-"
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
            wazuh_relay_timeout_seconds=7,
        )

        self.handler = None
        self.client_kwargs = {}

        def transport_handler(request):
            if self.handler is None:
                raise AssertionError("Unexpected HTTP request")
            return self.handler(request)

        self.transport = httpx.MockTransport(transport_handler)

        def client_factory(*args, **kwargs):
            self.client_kwargs.update(kwargs)
            return _REAL_ASYNC_CLIENT(
                *args,
                transport=self.transport,
                **kwargs,
            )

        self.client_patch = patch.object(
            wazuh_relay,
            "settings",
            self.settings,
        )
        self.client_patch.start()
        self.addCleanup(self.client_patch.stop)

        self.http_client_patch = patch.object(
            wazuh_relay.httpx,
            "AsyncClient",
            side_effect=client_factory,
        )
        self.mock_client = self.http_client_patch.start()
        self.addCleanup(self.http_client_patch.stop)

    def valid_alert(self):
        return {
            "timestamp": "2026-11-30T10:00:00Z",
            "rule.level": 12,
            "rule.id": "5710",
            "rule.description": "SSH authentication failure",
            "rule.groups": ["sshd", "authentication_failed"],
            "agent.id": "001",
            "agent.name": "worker-01",
            "data.srcip": "192.0.2.10",
            "data.dstip": "192.0.2.20",
        }

    async def test_success_uses_https_ca_and_bearer_token(self):
        self.handler = lambda request: httpx.Response(
            200,
            json={"alerts": [self.valid_alert()]},
            request=request,
        )

        events = await wazuh_relay.fetch_wazuh_events(
            limit=10,
            since_minutes=30,
        )

        self.assertEqual(len(events), 1)
        self.assertEqual(events[0].severity, "high")
        self.assertEqual(events[0].source_ip, "192.0.2.10")
        self.assertEqual(
            self.client_kwargs["verify"],
            str(self.ca_file),
        )
        self.assertEqual(self.client_kwargs["timeout"], 7)
        self.assertFalse(self.client_kwargs["follow_redirects"])

    async def test_http_error_is_normalized(self):
        self.handler = lambda request: httpx.Response(
            503,
            request=request,
        )

        with self.assertRaises(wazuh_relay.WazuhRelayError):
            await wazuh_relay.fetch_wazuh_events()

    async def test_timeout_is_normalized(self):
        def timeout_handler(request):
            raise httpx.TimeoutException(
                "test timeout",
                request=request,
            )

        self.handler = timeout_handler

        with self.assertRaises(wazuh_relay.WazuhRelayError):
            await wazuh_relay.fetch_wazuh_events()

    async def test_list_json_response_is_rejected(self):
        self.handler = lambda request: httpx.Response(
            200,
            json=[],
            request=request,
        )

        with self.assertRaisesRegex(
            wazuh_relay.WazuhRelayError,
            "invalid response",
        ):
            await wazuh_relay.fetch_wazuh_events()

    async def test_null_json_response_is_rejected(self):
        self.handler = lambda request: httpx.Response(
            200,
            json=None,
            request=request,
        )

        with self.assertRaisesRegex(
            wazuh_relay.WazuhRelayError,
            "invalid response",
        ):
            await wazuh_relay.fetch_wazuh_events()

    async def test_non_list_alerts_are_rejected(self):
        self.handler = lambda request: httpx.Response(
            200,
            json={"alerts": {}},
            request=request,
        )

        with self.assertRaisesRegex(
            wazuh_relay.WazuhRelayError,
            "invalid response",
        ):
            await wazuh_relay.fetch_wazuh_events()

    async def test_http_url_is_rejected_before_client_creation(self):
        self.settings.wazuh_relay_base_url = httpx.URL(
            "http://127.0.0.1:8765/"
        )

        with self.assertRaisesRegex(
            wazuh_relay.WazuhRelayError,
            "HTTPS",
        ):
            await wazuh_relay.fetch_wazuh_events()

        self.mock_client.assert_not_called()

    async def test_invalid_utf8_token_is_normalized(self):
        self.token_file.write_bytes(b"\xff\xfe")

        with self.assertRaisesRegex(
            wazuh_relay.WazuhRelayError,
            "Unable to read Relay credentials",
        ):
            await wazuh_relay.fetch_wazuh_events()

        self.mock_client.assert_not_called()


if __name__ == "__main__":
    unittest.main()
PY
