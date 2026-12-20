# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 8: Overall Verification of the Test Version
# Section: 8.5 DB Insert and Duplicate Handling
# Run on: security-core VM 220 (root)
# Script 13 of chapter 8 in this part

python3 - <<'PY'
import importlib.util
import json

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

class FakeTransaction:
    def __init__(self, connection):
        self.connection = connection

    def __enter__(self):
        self.connection.entered += 1
        return self

    def __exit__(self, exc_type, exc, tb):
        if exc_type is not None:
            self.connection.rolled_back += 1
        else:
            self.connection.committed += 1
        return False

class FakeConnection:
    def __init__(self, error=None):
        self.error = error
        self.entered = 0
        self.committed = 0
        self.rolled_back = 0
        self.executed = 0

    def transaction(self):
        return FakeTransaction(self)

    def execute(self, sql, event):
        self.executed += 1
        if self.error:
            raise self.error

alert = {
    "id": "test-event-001",
    "timestamp": "2026-11-18T12:00:00.000+0900",
    "rule": {"id": "100001", "level": 5},
    "agent": {"id": "001", "name": "test-agent"},
    "manager": {"name": "test-manager"},
    "decoder": {"name": "json"},
}

line = json.dumps(alert).encode()

# 1. INSERT succeeds
conn = FakeConnection()
module.process_line(conn, line)

assert conn.executed == 1
assert conn.committed == 1
assert conn.rolled_back == 0
print("INSERT SUCCESS: PASS")

# 2. Unique constraint violation
duplicate = module.psycopg.errors.UniqueViolation(
    "duplicate key"
)
conn = FakeConnection(duplicate)
module.process_line(conn, line)

assert conn.executed == 1
assert conn.rolled_back == 1
assert conn.committed == 0
print("DUPLICATE HANDLING: PASS")

# 3. Other DB error
other_error = module.psycopg.errors.OperationalError(
    "simulated database failure"
)
conn = FakeConnection(other_error)

try:
    module.process_line(conn, line)
except module.psycopg.errors.OperationalError:
    pass
else:
    raise AssertionError("OperationalError was swallowed")

assert conn.rolled_back == 1
print("OTHER DB ERROR PROPAGATION: PASS")

print("MOCK DB TRANSACTION TESTS: PASS")
PY
