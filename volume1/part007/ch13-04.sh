# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 13: Failed Saves at Rotation and Final Checks
# Section: 13.4 Rotation in the Middle of an Incomplete Line with a Failed Save
# Run on: security-core VM 220 (root)
# Script 4 of chapter 13 in this part

cat > /tmp/test_step330_33b.py <<'PY'
import importlib.util
import os
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "collector_step330_33b",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-33b-") as tmp:
    root = Path(tmp)
    c.ALERT_FILE = root / "alerts.json"
    c.STATE_FILE = root / "state.json"

    old_path = c.ALERT_FILE
    rotated_path = root / "alerts.json.1"

    # Old file contains an incomplete JSON line.
    old_path.write_bytes(b'{"id":"incomplete-old')
    old_handle = old_path.open("rb")
    old_inode = os.fstat(old_handle.fileno()).st_ino

    c.save_state(old_inode, 0)

    status, line, discarding = c.read_alert_line(old_handle)
    assert status == "incomplete"
    assert line is None
    assert not discarding
    line_start = 0
    print("PASS: incomplete line detected")

    # Simulate rotation and creation of a complete new event.
    old_path.rename(rotated_path)
    old_path.write_bytes(b'{"id":"new-event"}\n')
    new_inode = old_path.stat().st_ino

    assert new_inode != old_inode
    print("PASS: rotation detected")

    original_save_state = c.save_state
    attempts = {"count": 0}

    def fail_once(inode, offset):
        attempts["count"] += 1
        if attempts["count"] == 1:
            raise OSError("simulated state save failure")
        return original_save_state(inode, offset)

    c.save_state = fail_once
    active_handle = old_handle
    active_inode = old_inode

    try:
        # First attempt: state save fails.
        new_handle, new_stat = c.safe_open_current_alert_file()
        assert new_handle is not None
        assert new_stat.st_ino == new_inode

        try:
            c.save_state(new_stat.st_ino, 0)
        except OSError:
            new_handle.close()
            active_handle.seek(line_start)

        assert not active_handle.closed
        assert active_handle.tell() == line_start
        assert active_inode == old_inode
        assert c.load_state() == (old_inode, 0)
        print("PASS: failure preserves old handle and rewinds")

        # Second attempt: state save succeeds.
        new_handle, new_stat = c.safe_open_current_alert_file()
        assert new_handle is not None
        assert new_stat.st_ino == new_inode

        c.save_state(new_stat.st_ino, 0)

        active_handle.close()
        active_handle = new_handle
        active_inode = new_stat.st_ino

        assert active_inode == new_inode
        assert c.load_state() == (new_inode, 0)
        print("PASS: retry switches to new inode")

        # New file begins with a complete event.
        status, line, discarding = c.read_alert_line(active_handle)
        assert status == "line"
        assert line == b'{"id":"new-event"}\n'
        assert not discarding
        print("PASS: new event read from beginning")

        assert attempts["count"] == 2
        print("PASS: one failed save followed by successful retry")

    finally:
        c.save_state = original_save_state
        if not active_handle.closed:
            active_handle.close()

print("PASS: STEP330-33B ALL TESTS")
PY

python3 /tmp/test_step330_33b.py
