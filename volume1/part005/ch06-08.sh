# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 6: Comprehensive Tests of Huge Lines and Rotation
# Section: 6.4 When Saving the State Fails at Rotation
# Run on: security-core VM 220 (root)
# Script 8 of chapter 6 in this part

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

saved_attempts = []
rotation_info = {}
sleep_count = 0
old_handle_info = {}

class StopTest(Exception):
    pass

def fake_save_state(inode, offset):
    saved_attempts.append((inode, offset))
    if rotation_info and inode == rotation_info["new_inode"]:
        raise OSError("simulated state-save failure")

def forbidden_connect(*args, **kwargs):
    raise AssertionError("DB connection must not occur")

with tempfile.TemporaryDirectory(prefix="wazuh-rotation-fail-") as tmp:
    root = Path(tmp)
    alert_dir = root / "alerts"
    alert_dir.mkdir()

    alert_file = alert_dir / "alerts.json"
    rotated_file = alert_dir / "alerts.json.1"

    alert_file.write_bytes(
        b"A" * (m.MAX_ALERT_LINE_BYTES + 1 + m.READ_CHUNK_BYTES)
    )

    def fake_open_initial_file(state):
        handle = alert_file.open("rb")
        old_handle_info["handle"] = handle
        old_handle_info["inode"] = os.fstat(handle.fileno()).st_ino
        return handle, old_handle_info["inode"]

    def fake_sleep(seconds):
        global sleep_count
        sleep_count += 1

        if sleep_count == 1:
            alert_file.rename(rotated_file)
            alert_file.write_bytes(b"")
            rotation_info["new_inode"] = alert_file.stat().st_ino
            rotation_info["old_inode"] = rotated_file.stat().st_ino
            print("TEST: rotation completed")

        elif sleep_count == 2:
            old_handle_info["open_during_retry"] = (
                not old_handle_info["handle"].closed
            )
            old_handle_info["position_during_retry"] = (
                old_handle_info["handle"].tell()
            )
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
    assert saved_attempts == [(rotation_info["new_inode"], 0)]
    assert old_handle_info["open_during_retry"] is True
    assert old_handle_info["position_during_retry"] > 0
    assert old_handle_info["handle"].closed is True
    assert not (root / "state.json").exists()

    print("PASS: state-save failure detected")
    print("PASS: old file handle retained during retry")
    print("PASS: old file position preserved")
    print("PASS: old handle closed only during final cleanup")
    print("PASS: production DB untouched")
    print("PASS: production state untouched")
    print("ALL TESTS PASSED")
PY
