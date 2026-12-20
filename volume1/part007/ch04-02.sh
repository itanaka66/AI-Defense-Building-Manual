# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 4: Isolated Tests Using the Production Code
# Section: 4.2 Incomplete Lines and Rotation
# Run on: security-core VM 220 (root)
# Script 2 of chapter 4 in this part

python3 - <<'PY'
import importlib.util
import json
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "collector_step330_23",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-23d-") as tmp:
    root = Path(tmp)
    archive = root / "archive"
    archive.mkdir()

    old_file = root / "alerts.json"
    new_file = root / "new-alerts.json"

    old_file.write_bytes(b'{"id":"incomplete')
    c.ALERT_FILE = old_file
    c.ALERT_DIR = root
    c.STATE_FILE = root / "state.json"

    # Open old file and detect incomplete JSON line.
    handle = old_file.open("rb")
    old_inode = handle.fileno()
    old_inode = __import__("os").fstat(old_inode).st_ino

    status, line, _ = c.read_alert_line(handle)
    assert status == "incomplete"
    assert line is None
    print("PASS: incomplete old line detected")

    # Simulate log rotation: preserve old inode and create new alerts.json.
    old_path = archive / "alerts-old.json"
    old_file.rename(old_path)

    valid_alert = (
        b'{"id":"new-event","timestamp":"2026-11-19T00:00:00+00:00",'
        b'"rule":{"id":"100001","level":5},'
        b'"agent":{"id":"000","name":"test"},'
        b'"manager":{"name":"test"},'
        b'"decoder":{"name":"test"}}\n'
    )
    old_file.write_bytes(valid_alert)

    # Follow the production incomplete-line rotation branch.
    current_stat = c.ALERT_FILE.stat()
    assert current_stat.st_ino != old_inode

    new_handle, new_stat = c.safe_open_current_alert_file()
    assert new_handle is not None
    assert new_stat.st_ino == current_stat.st_ino

    c.save_state(new_stat.st_ino, 0)

    handle.close()
    handle = new_handle

    state = json.loads(c.STATE_FILE.read_text())
    assert state == {"inode": new_stat.st_ino, "offset": 0}
    print("PASS: new inode and offset 0 saved")

    # Ensure the old incomplete fragment is never returned as an event.
    status, line, _ = c.read_alert_line(handle)
    assert status == "line"
    parsed = json.loads(line)
    assert parsed["id"] == "new-event"
    assert parsed["id"] != "incomplete"
    print("PASS: valid new-file JSON read")
    print("PASS: incomplete old fragment not processed")

    handle.close()

print("PASS: STEP330-23D ALL TESTS")
PY
