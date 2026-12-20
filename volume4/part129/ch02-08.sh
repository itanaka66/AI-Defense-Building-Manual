# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 129 — Chapter 2: The Security Analysis API Tests
# Section: 2.3 HTTP Tests
# Run on: VM 230
# Script 8 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: make the invalid token test use the real authentication process
# Changes: only 1 test in the shadow test file

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py")
source = path.read_text()

old = '''    def test_analysis_invalid_token_returns_401(self):
        with patch("app.core.api_auth.verify_token", return_value=False):
            response = self.client.post(
                "/api/v1/analysis",
                headers={"Authorization": "Bearer invalid-token"},
                json=self._analysis_payload(),
            )

        self.assertEqual(response.status_code, 401)
'''

new = '''    def test_analysis_invalid_token_returns_401(self):
        response = self.client.post(
            "/api/v1/analysis",
            headers={"Authorization": "Bearer invalid-token"},
            json=self._analysis_payload(),
        )

        self.assertEqual(response.status_code, 401)
'''

if source.count(old) != 1:
    raise SystemExit("Stopped: target test is not exactly one place. File not changed.")

path.write_text(source.replace(old, new, 1))
print("invalid-token test replacement: OK")
PY
