# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 119 — Chapter 4: Always Closing SQLite Connections
# Section: 4.2 Tests
# Run on: VM 230
# Script 3 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add tests for normal and exceptional closing of SQLite connections
# Changes: only the shadow's test file

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_api_tokens.py")
source = path.read_text()

marker = "    def test_issue_persists_principal_and_only_secret_hash(self):\n"

test = '''    def test_connection_closes_on_success_and_exception(self):
        successful_conn = sqlite3.connect(":memory:")
        with patch.object(api_tokens, "_connect", return_value=successful_conn):
            with api_tokens._connection() as conn:
                conn.execute("SELECT 1")

        with self.assertRaises(sqlite3.ProgrammingError):
            successful_conn.execute("SELECT 1")

        failing_conn = sqlite3.connect(":memory:")
        with patch.object(api_tokens, "_connect", return_value=failing_conn):
            with self.assertRaisesRegex(RuntimeError, "expected failure"):
                with api_tokens._connection() as conn:
                    conn.execute("SELECT 1")
                    raise RuntimeError("expected failure")

        with self.assertRaises(sqlite3.ProgrammingError):
            failing_conn.execute("SELECT 1")

'''

if marker not in source:
    raise SystemExit("TEST_INSERTION_POINT_NOT_FOUND")

if "test_connection_closes_on_success_and_exception" in source:
    raise SystemExit("TEST_ALREADY_EXISTS")

path.write_text(source.replace(marker, test + marker, 1))
print("CONNECTION_TEST_ADDED")
PY
