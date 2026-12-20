# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 1: Guaranteeing No Duplicates
# Section: 1.5 Testing Duplicate Handling on the Collector Side
# Run on: security-core VM 220 (root)
# Script 8 of chapter 1 in this part

python3 - <<'PY'
import importlib.util
from unittest.mock import patch
import psycopg
import json

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

class FakeTransaction:
    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc_value, traceback):
        return False

class FakeConnection:
    def __init__(self):
        self.calls = 0
        self.transactions = 0

    def transaction(self):
        self.transactions += 1
        return FakeTransaction()

    def execute(self, sql, event):
        self.calls += 1
        assert sql == m.INSERT_SQL

        if self.calls == 1:
            return

        raise psycopg.errors.UniqueViolation(
            "duplicate key value violates unique constraint"
        )

connection = FakeConnection()
line = json.dumps({"id": "duplicate-test-325"}).encode()

with patch.object(
    m,
    "extract_event",
    return_value={"event_id": "duplicate-test-325"},
):
    m.process_line(connection, line)
    m.process_line(connection, line)

assert connection.calls == 2
assert connection.transactions == 2

print("PASS: first INSERT accepted by mock")
print("PASS: second INSERT raised UniqueViolation")
print("PASS: duplicate handled without propagation")
print("PASS: transactions =", connection.transactions)
print("PASS: execute calls =", connection.calls)
print("PASS: no production DB connection")
PY
