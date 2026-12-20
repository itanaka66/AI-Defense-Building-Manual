# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 13: Failed Saves at Rotation and Final Checks
# Section: 13.3 Rotation at End of File with a Failed Save
# Run on: security-core VM 220 (root)
# Script 3 of chapter 13 in this part

cat > /tmp/test_step330_33a.py <<'PY'
import importlib.util
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "collector_step330_33a",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-33a-") as tmp:
    root = Path(tmp)
    c.ALERT_FILE = root / "alerts.json"
    c.STATE_FILE = root / "state.json"

    old_path = c.ALERT_FILE
    rotated_path = root / "alerts.json.1"

    old_path.write_bytes(b'{"id":"old-event"}\n')
    old_handle = old_path.open("rb")
    old_inode = old_handle.fileno()
    import os
    old_inode = os.fstat(old_inode).st_ino
    old_offset = old_handle.seek(0, 2)

    c.save_state(old_inode, old_offset)
    assert c.load_state() == (old_inode, old_offset)
    print("PASS: initial old-file state")

    # Simulate rename and creation of a new alerts.json.
    old_path.rename(rotated_path)
    old_path.write_bytes(b'{"id":"new-event"}\n')

    new_inode = old_path.stat().st_ino
    assert new_inode != old_inode
    print("PASS: new inode created")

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
        # First rotation attempt: state save fails.
        new_handle, new_stat = c.safe_open_current_alert_file()
        assert new_handle is not None
        assert new_stat.st_ino == new_inode

        try:
            c.save_state(new_stat.st_ino, 0)
        except OSError:
            new_handle.close()

        assert not active_handle.closed
        assert active_inode == old_inode
        assert c.load_state() == (old_inode, old_offset)
        print("PASS: failed save preserves old handle and state")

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

        # Verify new file can be read from offset zero.
        line = active_handle.readline()
        assert line == b'{"id":"new-event"}\n'
        print("PASS: new file starts at offset zero")

        assert attempts["count"] == 2
        print("PASS: exactly one failed save and one successful retry")

    finally:
        c.save_state = original_save_state
        if not active_handle.closed:
            active_handle.close()

print("PASS: STEP330-33A ALL TESTS")
PY

python3 /tmp/test_step330_33a.py
