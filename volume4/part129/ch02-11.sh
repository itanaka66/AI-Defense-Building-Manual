# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 129 — Chapter 2: The Security Analysis API Tests
# Section: 2.3 HTTP Tests
# Run on: VM 230
# Script 11 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: make the successful Wazuh analysis test use real token authentication
# Changes: only 1 test in the shadow test file

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py")
source = path.read_text()

old = '''        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[self.event]),
            ),
            patch(
                "app.api.wazuh.SecurityAnalysisOrchestrator",
                return_value=orchestrator,
            ),
            patch("app.api.wazuh.save_analysis"),
        ):
            response = self.client.post(
                "/api/v1/wazuh/analyze",
                headers={"Authorization": "Bearer valid-analyze-token"},
                json={
                    "limit": 10,
                    "since_minutes": 30,
                    "requested_language": "ja",
                },
            )
'''

new = '''        with (
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[self.event]),
            ),
            patch(
                "app.api.wazuh.SecurityAnalysisOrchestrator",
                return_value=orchestrator,
            ),
            patch("app.api.wazuh.save_analysis"),
        ):
            response = self.client.post(
                "/api/v1/wazuh/analyze",
                headers=self.analyze_headers,
                json={
                    "limit": 10,
                    "since_minutes": 30,
                    "requested_language": "ja",
                },
            )
'''

if source.count(old) != 1:
    raise SystemExit("Stopped: target block is not exactly one place. File not changed.")

path.write_text(source.replace(old, new, 1))
print("Wazuh success test replacement: OK")
PY
