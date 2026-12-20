# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 9: Failures When Saving the State, and a File Descriptor Fix
# Section: 9.1 Failures Partway Through Saving
# Run on: security-core VM 220 (root)
# Script 1 of chapter 9 in this part

cat > /tmp/test_step330_28b.py <<'PY'
import importlib.util
import json
import os
import tempfile
from pathlib import Path
from unittest.mock import patch

spec = importlib.util.spec_from_file_location(
    "collector_step330_28b",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-28b-") as tmp:
    root = Path(tmp)
    c.STATE_FILE = root / "state.json"
    state = c.STATE_FILE

    old = {"inode": 111, "offset": 222}
    new = {"inode": 333, "offset": 444}

    # 1. Normal save and JSON integrity.
    c.save_state(new["inode"], new["offset"])
    assert json.loads(state.read_text()) == new
    print("PASS: normal save and JSON integrity")

    # 2. Temporary file permissions and no leftovers.
    assert state.stat().st_mode & 0o777 == 0o600
    assert list(root.glob(".state-*")) == []
    print("PASS: mode 600 and no temporary leftovers")

    # Prepare an existing state for failure tests.
    state.write_text(json.dumps(old), encoding="utf-8")

    # 3. File fsync failure: old state must remain.
    original_fsync = os.fsync
    calls = {"count": 0}

    def fail_first_fsync(fd):
        calls["count"] += 1
        if calls["count"] == 1:
            raise OSError("simulated file fsync failure")
        return original_fsync(fd)

    with patch.object(c.os, "fsync", fail_first_fsync):
        try:
            c.save_state(new["inode"], new["offset"])
        except OSError:
            pass
        else:
            raise AssertionError("fsync failure was not propagated")

    assert json.loads(state.read_text()) == old
    assert list(root.glob(".state-*")) == []
    print("PASS: file fsync failure preserves old state")

    # 4. os.replace failure: old state must remain.
    with patch.object(
        c.os,
        "replace",
        side_effect=OSError("simulated replace failure"),
    ):
        try:
            c.save_state(new["inode"], new["offset"])
        except OSError:
            pass
        else:
            raise AssertionError("replace failure was not propagated")

    assert json.loads(state.read_text()) == old
    assert list(root.glob(".state-*")) == []
    print("PASS: replace failure preserves old state")

    # 5. Directory fsync failure happens after replacement.
    calls = {"count": 0}

    def fail_second_fsync(fd):
        calls["count"] += 1
        if calls["count"] == 2:
            raise OSError("simulated directory fsync failure")
        return original_fsync(fd)

    with patch.object(c.os, "fsync", fail_second_fsync):
        try:
            c.save_state(new["inode"], new["offset"])
        except OSError:
            pass
        else:
            raise AssertionError("directory fsync failure was not propagated")

    # Replacement already happened; new JSON should be visible.
    assert json.loads(state.read_text()) == new
    assert list(root.glob(".state-*")) == []
    print("PASS: directory fsync failure propagated after replacement")
    print("INFO: replacement is visible; crash durability is not guaranteed")

print("PASS: STEP330-28B ALL TESTS")
PY

python3 /tmp/test_step330_28b.py
