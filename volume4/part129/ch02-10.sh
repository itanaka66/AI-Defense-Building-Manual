# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 129 — Chapter 2: The Security Analysis API Tests
# Section: 2.3 HTTP Tests
# Run on: VM 230
# Script 10 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: make the successful analysis test use real token authentication
# Changes: only 1 test in the shadow test file

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py")
source = path.read_text()

old = '''        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.analysis.SecurityAnalysisOrchestrator",
                return_value=orchestrator,
            ),
            patch("app.api.analysis.save_analysis"),
        ):
            response = self.client.post(
                "/api/v1/analysis",
                headers={"Authorization": "Bearer valid-analyze-token"},
                json=self._analysis_payload(),
            )
'''

new = '''        with (
            patch(
                "app.api.analysis.SecurityAnalysisOrchestrator",
                return_value=orchestrator,
            ),
            patch("app.api.analysis.save_analysis"),
        ):
            response = self.client.post(
                "/api/v1/analysis",
                headers=self.analyze_headers,
                json=self._analysis_payload(),
            )
'''

if source.count(old) != 1:
    raise SystemExit("Stopped: target block is not exactly one place. File not changed.")

path.write_text(source.replace(old, new, 1))
print("analysis success test replacement: OK")
PY
