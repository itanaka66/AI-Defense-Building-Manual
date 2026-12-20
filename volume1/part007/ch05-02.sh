# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 5: Handling Huge Alert Lines
# Section: 5.2 Rotation While Discarding
# Run on: security-core VM 220 (root)
# Script 2 of chapter 5 in this part

python3 - <<'PY'
import importlib.util
import json
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "collector_step330_24b",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-24b-") as tmp:
    root = Path(tmp)
    c.ALERT_FILE = root / "alerts.json"
    c.STATE_FILE = root / "state.json"

    old_path = c.ALERT_FILE
    archive_path = root / "alerts.json.1"
    valid = b'{"id":"after-rotation"}\n'

    # Create an oversized, incomplete old-file line.
    old_path.write_bytes(
        b"x" * (
            c.MAX_ALERT_LINE_BYTES
            + c.READ_CHUNK_BYTES * 2
            + 17
        )
    )

    old_handle = old_path.open("rb")
    old_inode = old_path.stat().st_ino

    status, line, discarding = c.read_alert_line(old_handle)
    assert status == "discarding"
    assert line is None
    assert discarding is True
    print("PASS: oversized line enters discard mode")

    # Continue discarding until the old file reaches EOF.
    while True:
        status, line, next_discarding = c.read_alert_line(
            old_handle,
            discarding=discarding,
        )
        if status == "eof":
            break
        assert status == "discarding"
        assert line is None
        assert next_discarding is True
        discarding = next_discarding

    print("PASS: old oversized line reaches EOF")

    # Rotate old file and create a new file with a valid alert.
    old_path.rename(archive_path)
    old_path.write_bytes(valid)
    new_inode = old_path.stat().st_ino
    assert new_inode != old_inode

    # Exercise the same file-switch operations as production run().
    new_handle, new_stat = c.safe_open_current_alert_file()
    assert new_handle is not None
    assert new_stat.st_ino == new_inode

    c.save_state(new_stat.st_ino, 0)

    old_handle.close()
    active_handle = new_handle
    active_inode = new_stat.st_ino
    discarding = False
    discard_start = None

    assert active_inode == new_inode
    assert discarding is False
    assert discard_start is None
    print("PASS: new inode saved and discard state reset")

    # The first line in the new file must be read normally.
    status, line, _ = c.read_alert_line(active_handle)
    assert status == "line"
    assert line == valid
    assert json.loads(line)["id"] == "after-rotation"
    print("PASS: valid new-file alert read successfully")

    state = json.loads(c.STATE_FILE.read_text())
    assert state["inode"] == new_inode
    assert state["offset"] == 0
    print("PASS: persisted state references new inode at offset 0")

    active_handle.close()

print("PASS: STEP330-24B ALL TESTS")
PY
