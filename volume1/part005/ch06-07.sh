# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 6: Comprehensive Tests of Huge Lines and Rotation
# Section: 6.3 Rotation While Skipping
# Run on: security-core VM 220 (root)
# Script 7 of chapter 6 in this part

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
sleep_count = 0
rotation_info = {}

class StopTest(Exception):
    pass

def fake_save_state(inode, offset):
    saved_states.append((inode, offset))

def forbidden_connect(*args, **kwargs):
    raise AssertionError("DB connection must not occur")

with tempfile.TemporaryDirectory(prefix="wazuh-rotation-run-") as tmp:
    root = Path(tmp)
    alert_dir = root / "alerts"
    alert_dir.mkdir()

    alert_file = alert_dir / "alerts.json"
    rotated_file = alert_dir / "alerts.json.1"

    # Huge incomplete line, long enough to hit EOF after the first read.
    alert_file.write_bytes(
        b"A" * (m.MAX_ALERT_LINE_BYTES + 1 + m.READ_CHUNK_BYTES)
    )

    def fake_open_initial_file(state):
        handle = alert_file.open("rb")
        inode = os.fstat(handle.fileno()).st_ino
        return handle, inode

    def fake_sleep(seconds):
        global sleep_count
        sleep_count += 1

        if sleep_count == 1:
            old_inode = alert_file.stat().st_ino
            alert_file.rename(rotated_file)
            alert_file.write_bytes(b"")
            rotation_info["old_inode"] = old_inode
            rotation_info["new_inode"] = alert_file.stat().st_ino
            print("TEST: log rotated during oversized-line discard")

        elif sleep_count == 2:
            raise StopTest()

    with (
        patch.object(m, "ALERT_FILE", alert_file),
        patch.object(m, "ALERT_DIR", alert_dir),
        patch.object(m, "STATE_FILE", root / "state.json"),
        patch.object(m, "load_state", lambda: None),
        patch.object(m, "open_initial_file", fake_open_initial_file),
        patch.object(m, "save_state", fake_save_state),
        patch.object(m.psycopg, "connect", forbidden_connect),
        patch.object(m.time, "sleep", fake_sleep),
    ):
        try:
            m.run()
        except StopTest:
            pass

    assert rotation_info["old_inode"] != rotation_info["new_inode"]
    assert saved_states == [(rotation_info["new_inode"], 0)]
    assert not (root / "state.json").exists()

    print("PASS: oversized line entered discard mode")
    print("PASS: rotation detected during discard")
    print("PASS: new inode saved with offset 0")
    print("PASS: production DB was not accessed")
    print("PASS: production state file was not modified")
    print("ALL ROTATION TESTS PASSED")
PY
