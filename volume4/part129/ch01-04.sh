# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 129 — Chapter 1: The Wazuh API Tests
# Section: 1.2 A Temporary DB and Real Tokens
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: change the Wazuh API edge case tests to real token authentication
# Changes: only the authentication parts of the shadow test file

/opt/ai-defense-manager/venv/bin/python -c '
from pathlib import Path

p = Path("/var/tmp/ai-defense-manager-shadow/tests/test_wazuh_api_edges.py")
s = p.read_text()

replacements = [
    (
        """        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[self.event]),
            ) as fetch,
        ):
            response = self.client.get(
                "/api/v1/wazuh/events?limit=10&since_minutes=30",
                headers=self.headers,
            )
""",
        """        with patch(
            "app.api.wazuh.fetch_wazuh_events",
            new=AsyncMock(return_value=[self.event]),
        ) as fetch:
            response = self.client.get(
                "/api/v1/wazuh/events?limit=10&since_minutes=30",
                headers=self.read_headers,
            )
"""
    ),
    (
        """    def test_get_events_invalid_token_returns_401(self):
        with patch("app.core.api_auth.verify_token", return_value=False):
            response = self.client.get(
                "/api/v1/wazuh/events", headers=self.headers
            )
        self.assertEqual(response.status_code, 401)
""",
        """    def test_get_events_invalid_token_returns_401(self):
        response = self.client.get(
            "/api/v1/wazuh/events",
            headers={"Authorization": "Bearer invalid-token"},
        )
        self.assertEqual(response.status_code, 401)
"""
    ),
    (
        """    def test_get_events_insufficient_scope_returns_403(self):
        with patch(
            "app.core.api_auth.verify_token",
            side_effect=PermissionError("insufficient scope"),
        ):
            response = self.client.get(
                "/api/v1/wazuh/events", headers=self.headers
            )
        self.assertEqual(response.status_code, 403)
""",
        """    def test_get_events_insufficient_scope_returns_403(self):
        response = self.client.get(
            "/api/v1/wazuh/events", headers=self.headers
        )
        self.assertEqual(response.status_code, 403)
"""
    ),
    (
        """        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(
                    side_effect=WazuhRelayError("relay unavailable")
                ),
            ),
        ):
            response = self.client.get(
                "/api/v1/wazuh/events", headers=self.headers
            )
""",
        """        with patch(
            "app.api.wazuh.fetch_wazuh_events",
            new=AsyncMock(
                side_effect=WazuhRelayError("relay unavailable")
            ),
        ):
            response = self.client.get(
                "/api/v1/wazuh/events", headers=self.read_headers
            )
"""
    ),
    (
        """    def test_post_analyze_insufficient_scope_returns_403(self):
        with patch(
            "app.core.api_auth.verify_token",
            side_effect=PermissionError("insufficient scope"),
        ):
            response = self._post_analyze()
        self.assertEqual(response.status_code, 403)
""",
        """    def test_post_analyze_insufficient_scope_returns_403(self):
        response = self.client.post(
            "/api/v1/wazuh/analyze",
            headers=self.read_headers,
            json={
                "limit": 10,
                "since_minutes": 30,
                "requested_language": "ja",
            },
        )
        self.assertEqual(response.status_code, 403)
"""
    ),
    (
        """        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[]),
            ),
        ):
""",
        """        with patch(
            "app.api.wazuh.fetch_wazuh_events",
            new=AsyncMock(return_value=[]),
        ):
"""
    ),
    (
        """        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(
                    side_effect=WazuhRelayError("relay unavailable")
                ),
            ),
        ):
""",
        """        with patch(
            "app.api.wazuh.fetch_wazuh_events",
            new=AsyncMock(
                side_effect=WazuhRelayError("relay unavailable")
            ),
        ):
"""
    ),
    (
        """        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[self.event]),
            ),
""",
        """        with (
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[self.event]),
            ),
"""
    ),
]

for old, new in replacements:
    count = s.count(old)
    if count != 1:
        raise SystemExit(f"Expected one match, found {count}: {old[:70]!r}")
    s = s.replace(old, new, 1)

p.write_text(s)
print(f"Applied {len(replacements)} checked replacements")
'
