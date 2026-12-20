# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 1: Tests for 503 on DB Failure
# Section: 1.1 The Execution API
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add a 503 test for DB failure in the execution API
# Changes: only the shadow's tests/test_execution_api.py

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_api.py")
source = path.read_text()

marker = '\n\nif __name__ == "__main__":\n'
test = '''

    def test_claim_returns_503_when_database_is_unavailable(self):
        with patch(
            "app.api.executions.claim_execution_from_database",
            side_effect=sqlite3.OperationalError("database is locked"),
        ):
            response = self.claim()

        self.assertEqual(response.status_code, 503, response.text)
        self.assertEqual(
            response.json()["detail"],
            "Execution service unavailable",
        )
'''

if source.count(marker) != 1:
    raise SystemExit("expected insertion marker exactly once; no changes made")

path.write_text(source.replace(marker, test + marker, 1))
print("db_error_503_test_added: yes")
PY
