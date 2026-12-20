# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 7: Comprehensive Tests of DB Failures and Reprocessing
# Section: 7.2 Reprocessing After a Failed State Save and Preventing Duplicates
# Run on: security-core VM 220 (root)
# Script 2 of chapter 7 in this part

python3 - <<'PY'
import importlib.util
import tempfile
from pathlib import Path
from unittest.mock import patch
import os
import json

spec = importlib.util.spec_from_file_location(
    "collector_test",
    "/tmp/wazuh-collector-hardening-test.py",
)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

inserted_ids = set()
insert_attempts = []
successful_inserts = []
duplicate_count = 0
save_attempts = []
sleep_count = 0
connections = []

class StopTest(Exception):
    pass

class FakeTransaction:
    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc_value, traceback):
        return False

class FakeConnection:
    def __init__(self):
        self.closed = False

    def transaction(self):
        return FakeTransaction()

    def execute(self, sql, event):
        global duplicate_count
        event_id = event["event_id"]
        insert_attempts.append(event_id)

        if event_id in inserted_ids:
            duplicate_count += 1
            raise m.psycopg.errors.UniqueViolation(
                "duplicate event"
            )

        inserted_ids.add(event_id)
        successful_inserts.append(event_id)

    def close(self):
        self.closed = True

def fake_connect(*args, **kwargs):
    connection = FakeConnection()
    connections.append(connection)
    return connection

def fake_save_state(inode, offset):
    save_attempts.append((inode, offset))
    if len(save_attempts) == 1:
        raise OSError("simulated state save failure")

def fake_sleep(seconds):
    global sleep_count
    sleep_count += 1
    if sleep_count == 2:
        raise StopTest()

with tempfile.TemporaryDirectory(prefix="wazuh-state-retry-") as tmp:
    root = Path(tmp)
    alert_dir = root / "alerts"
    alert_dir.mkdir()

    alert_file = alert_dir / "alerts.json"
    line = (
        b'{"id":"step315-run-event",'
        b'"timestamp":"2026-11-18T15:00:00+09:00",'
        b'"rule":{"id":"100001","level":5,"description":"test"},'
        b'"agent":{"id":"001","name":"test-agent"},'
        b'"manager":{"name":"test-manager"},'
        b'"decoder":{"name":"test-decoder"}}\n'
    )
    alert_file.write_bytes(line)
    inode = alert_file.stat().st_ino

    def fake_open_initial_file(state):
        handle = alert_file.open("rb")
        return handle, os.fstat(handle.fileno()).st_ino

    with (
        patch.object(m, "ALERT_FILE", alert_file),
        patch.object(m, "ALERT_DIR", alert_dir),
        patch.object(m, "STATE_FILE", root / "state.json"),
        patch.object(m, "load_state", lambda: None),
        patch.object(m, "open_initial_file", fake_open_initial_file),
        patch.object(m, "save_state", fake_save_state),
        patch.object(m.psycopg, "connect", fake_connect),
        patch.object(m.time, "sleep", fake_sleep),
    ):
        try:
            m.run()
        except StopTest:
            pass

    print("Insert attempts:", insert_attempts)
    print("Successful inserts:", successful_inserts)
    print("Duplicate count:", duplicate_count)
    print("State save attempts:", save_attempts)

    assert insert_attempts == [
        "step315-run-event",
        "step315-run-event",
    ]
    assert successful_inserts == ["step315-run-event"]
    assert duplicate_count == 1
    assert len(save_attempts) == 2
    assert save_attempts[0] == (inode, len(line))
    assert save_attempts[1] == (inode, len(line))
    assert not (root / "state.json").exists()
    assert all(c.closed for c in connections)

    print("PASS: DB insert succeeded once")
    print("PASS: failed state save caused event retry")
    print("PASS: duplicate was rejected")
    print("PASS: second state save succeeded")
    print("PASS: production state untouched")
    print("ALL TESTS PASSED")
PY
