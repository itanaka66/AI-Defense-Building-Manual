# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 12: Reprocessing Duplicates and Failed State Saves
# Section: 12.2 Reprocessing a Duplicate
# Run on: security-core VM 220 (root)
# Script 1 of chapter 12 in this part

cat > /tmp/test_step330_31d.py <<'PY'
import importlib.util
from contextlib import contextmanager

import psycopg

spec = importlib.util.spec_from_file_location(
    "collector_step330_31d",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)


class FakeConnection:
    def __init__(self):
        self.ids = set()
        self.calls = 0

    @contextmanager
    def transaction(self):
        yield

    def execute(self, sql, event):
        self.calls += 1
        event_id = event["event_id"]

        if event_id in self.ids:
            raise psycopg.errors.UniqueViolation(
                "duplicate event_id"
            )

        self.ids.add(event_id)


connection = FakeConnection()

event = {
    "event_id": "step330-31d-test-event",
}

# Mock extraction to isolate process_line's DB behavior.
original_extract = c.extract_event
c.extract_event = lambda alert: event

try:
    # First delivery.
    c.process_line(connection, b'{"id":"step330-31d-test-event"}')
    assert connection.ids == {event["event_id"]}
    assert connection.calls == 1
    print("PASS: first insert")

    # Retry after simulated state-save failure.
    c.process_line(connection, b'{"id":"step330-31d-test-event"}')
    assert connection.ids == {event["event_id"]}
    assert connection.calls == 2
    print("PASS: duplicate retry handled")

    # A subsequent different event must still be accepted.
    next_event = {"event_id": "step330-31d-next-event"}
    c.extract_event = lambda alert: next_event

    c.process_line(connection, b'{"id":"step330-31d-next-event"}')
    assert connection.ids == {
        "step330-31d-test-event",
        "step330-31d-next-event",
    }
    assert connection.calls == 3
    print("PASS: subsequent event accepted")

finally:
    c.extract_event = original_extract

print("PASS: STEP330-31D ALL TESTS")
PY

python3 /tmp/test_step330_31d.py
