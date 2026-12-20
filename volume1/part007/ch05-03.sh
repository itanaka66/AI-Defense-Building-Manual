# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 5: Handling Huge Alert Lines
# Section: 5.3 Saving the Position After Discarding and Resuming
# Run on: security-core VM 220 (root)
# Script 3 of chapter 5 in this part

python3 - <<'PY'
import importlib.util
import json
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "collector_step330_24c_retry",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-24c-retry-") as tmp:
    root = Path(tmp)
    c.STATE_FILE = root / "state.json"
    alert_path = root / "alerts.json"

    valid = b'{"id":"after-large-line"}\n'
    oversized = (
        b"x" * (c.MAX_ALERT_LINE_BYTES + c.READ_CHUNK_BYTES * 2)
        + b"\n"
    )
    alert_path.write_bytes(oversized + valid)

    with alert_path.open("rb") as handle:
        status, line, discarding = c.read_alert_line(handle)
        assert status == "discarding"
        assert discarding is True

        while True:
            status, line, next_discarding = c.read_alert_line(
                handle,
                discarding=True,
            )
            if status == "oversized":
                break
            assert status == "discarding"
            assert next_discarding is True

        c.save_state(alert_path.stat().st_ino, handle.tell())

        state = json.loads(c.STATE_FILE.read_text())
        assert state["inode"] == alert_path.stat().st_ino
        assert state["offset"] == len(oversized)
        print("PASS: oversized-line offset persisted")

        status, line, _ = c.read_alert_line(handle)
        assert status == "line"
        assert line == valid
        print("PASS: following valid alert preserved")

    # Production load_state returns (inode, offset).
    saved_inode, saved_offset = c.load_state()
    assert saved_inode == alert_path.stat().st_ino
    assert saved_offset == len(oversized)
    print("PASS: load_state restored inode and offset")

    with alert_path.open("rb") as resumed:
        resumed.seek(saved_offset)
        status, line, _ = c.read_alert_line(resumed)
        assert status == "line"
        assert line == valid
        print("PASS: restart resumes after oversized line")

print("PASS: STEP330-24C ALL TESTS")
PY
