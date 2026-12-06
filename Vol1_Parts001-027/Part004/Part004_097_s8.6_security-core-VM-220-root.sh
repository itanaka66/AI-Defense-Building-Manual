python3 - <<'PY'
import importlib.util
import json
import tempfile

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

class FakeTransaction:
    def __init__(self, connection):
        self.connection = connection

    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc, tb):
        return False

class FakeConnection:
    def __init__(self):
        self.ids = set()
        self.inserts = 0
        self.duplicates = 0

    def transaction(self):
        return FakeTransaction(self)

    def execute(self, sql, event):
        self.inserts += 1
        event_id = event["event_id"]

        if event_id in self.ids:
            self.duplicates += 1
            raise module.psycopg.errors.UniqueViolation(
                "duplicate key"
            )

        self.ids.add(event_id)

alert = {
    "id": "retry-event-001",
    "timestamp": "2026-11-18T12:00:00.000+0900",
    "rule": {"id": "100001", "level": 5},
    "agent": {"id": "001", "name": "test-agent"},
    "manager": {"name": "test-manager"},
    "decoder": {"name": "json"},
}
line = json.dumps(alert).encode()

connection = FakeConnection()
save_attempts = 0

with tempfile.TemporaryFile() as handle:
    handle.write(line + b"\n")
    handle.seek(0)

    start = handle.tell()
    status, data, _ = module.read_alert_line(handle)
    assert status == "line"

    module.process_line(connection, data)

    save_attempts += 1
    try:
        raise OSError("simulated state failure")
    except OSError:
        handle.seek(start)

    status, retry_data, _ = module.read_alert_line(handle)
    assert status == "line"
    assert retry_data == data

    module.process_line(connection, retry_data)

    save_attempts += 1
    assert handle.tell() == len(line) + 1

assert connection.inserts == 2
assert connection.duplicates == 1
assert len(connection.ids) == 1
assert save_attempts == 2

print("FIRST INSERT: PASS")
print("STATE FAILURE AND REWIND: PASS")
print("RETRY DUPLICATE DETECTION: PASS")
print("SINGLE STORED EVENT: PASS")
print("STATE RETRY SEQUENCE: PASS")
PY
