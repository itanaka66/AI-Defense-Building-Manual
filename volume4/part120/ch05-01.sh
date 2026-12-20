# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 120 — Chapter 5: Calling the Analysis APIs with a Token Without a Principal ID
# Section: 5.1 The Analysis API
# Run on: VM 230
# Script 1 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add tests rejecting an unassigned principal in the analysis API
# Changes: shadow test file only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_analysis_identity_api.py")
source = path.read_text()

marker = '\n\nif __name__ == "__main__":\n'
test = '''

    def test_analysis_api_rejects_unassigned_principal(self):
        _, unassigned_token = api_tokens.issue_token(
            "analysis-unassigned-test",
            {"analyze"},
            1,
            principal_id=None,
        )

        with patch(
            "app.api.analysis.SecurityAnalysisOrchestrator"
        ) as orchestrator:
            response = self.client.post(
                "/api/v1/analysis",
                headers={"Authorization": f"Bearer {unassigned_token}"},
                json={"events": []},
            )

        self.assertEqual(response.status_code, 401, response.text)
        orchestrator.assert_not_called()

        conn = sqlite3.connect(self.db_path)
        try:
            count = conn.execute(
                "SELECT COUNT(*) FROM analysis_runs"
            ).fetchone()[0]
        finally:
            conn.close()

        self.assertEqual(count, 0)
'''

if "test_analysis_api_rejects_unassigned_principal" in source:
    raise SystemExit("TEST_ALREADY_EXISTS")
if marker not in source:
    raise SystemExit("INSERT_MARKER_NOT_FOUND")

path.write_text(source.replace(marker, test + marker))
print("UNASSIGNED_PRINCIPAL_TEST_ADDED")
PY
