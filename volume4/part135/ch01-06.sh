# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 1: Tests for 503 on DB Failure
# Section: 1.2 The Recovery API
# Run on: VM 230
# Script 6 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add a 503 test for DB failure in the recovery API
# Changes: only the shadow's tests/test_recovery_api.py

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py")
source = path.read_text()

marker = '\n\nif __name__ == "__main__":\n'
test = '''

    def test_resolve_returns_503_when_database_is_unavailable(self):
        with patch(
            "app.api.recovery.resolve_execution_recovery_from_database",
            side_effect=sqlite3.OperationalError("database is locked"),
        ):
            response = self.post(self.recovery_token)

        self.assertEqual(response.status_code, 503, response.text)
        self.assertEqual(
            response.json()["detail"],
            "Recovery service unavailable",
        )
'''

if source.count(marker) != 1:
    raise SystemExit("expected insertion marker exactly once; no changes made")

path.write_text(source.replace(marker, test + marker, 1))
print("recovery_db_error_503_test_added: yes")
PY
