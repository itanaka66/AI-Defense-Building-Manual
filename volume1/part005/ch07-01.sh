# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 7: Comprehensive Tests of DB Failures and Reprocessing
# Section: 7.1 Reconnecting When the DB Connection Is Lost
# Run on: security-core VM 220 (root)
# Script 1 of chapter 7 in this part

python3 - <<'PY'
import importlib.util
import tempfile
from pathlib import Path
from unittest.mock import patch
import os

spec = importlib.util.spec_from_file_location(
    "collector_test",
    "/tmp/wazuh-collector-hardening-test.py",
)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

saved_states = []
processed_lines = []
connections = []
sleep_count = 0
connection_attempts = 0

class StopTest(Exception):
    pass

class FakeConnection:
    def __init__(self, number):
        self.number = number
        self.closed = False
        self.close_count = 0

    def close(self):
        self.close_count += 1
        self.closed = True

def fake_connect(*args, **kwargs):
    global connection_attempts
    connection_attempts += 1
    connection = FakeConnection(connection_attempts)
    connections.append(connection)
    return connection

def fake_process_line(connection, line):
    processed_lines.append((connection.number, line))

    if len(processed_lines) == 1:
        raise OSError("simulated database connection failure")

def fake_save_state(inode, offset):
    saved_states.append((inode, offset))

def fake_sleep(seconds):
    global sleep_count
    sleep_count += 1

    if sleep_count == 2:
        raise StopTest()

with tempfile.TemporaryDirectory(prefix="wazuh-db-reconnect-") as tmp:
    root = Path(tmp)
    alert_dir = root / "alerts"
    alert_dir.mkdir()

    alert_file = alert_dir / "alerts.json"
    line = b'{"id":"retry-event","rule":{"id":"200003","level":7}}\n'
    alert_file.write_bytes(line)

    def fake_open_initial_file(state):
        handle = alert_file.open("rb")
        inode = os.fstat(handle.fileno()).st_ino
        return handle, inode

    with (
        patch.object(m, "ALERT_FILE", alert_file),
        patch.object(m, "ALERT_DIR", alert_dir),
        patch.object(m, "STATE_FILE", root / "state.json"),
        patch.object(m, "load_state", lambda: None),
        patch.object(m, "open_initial_file", fake_open_initial_file),
        patch.object(m, "save_state", fake_save_state),
        patch.object(m.psycopg, "connect", fake_connect),
        patch.object(m, "process_line", fake_process_line),
        patch.object(m.time, "sleep", fake_sleep),
    ):
        try:
            m.run()
        except StopTest:
            pass

    print("Connection attempts:", connection_attempts)
    print("Processed attempts:", len(processed_lines))
    print("Saved states:", saved_states)

    assert connection_attempts == 2
    assert len(processed_lines) == 2
    assert processed_lines[0][1] == line
    assert processed_lines[1][1] == line
    assert processed_lines[0][0] == 1
    assert processed_lines[1][0] == 2
    assert connections[0].closed is True
    assert connections[0].close_count >= 1
    assert connections[1].closed is True
    assert saved_states == [
        (os.stat(alert_file).st_ino, len(line))
    ]
    assert not (root / "state.json").exists()

    print("PASS: first DB processing attempt failed")
    print("PASS: failed connection was closed")
    print("PASS: new DB connection established")
    print("PASS: same event retried from original position")
    print("PASS: state saved only after successful processing")
    print("PASS: all test connections closed")
    print("PASS: production state file untouched")
    print("ALL TESTS PASSED")
PY
