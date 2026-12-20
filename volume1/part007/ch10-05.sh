# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 10: Adding Validation of the Values Saved
# Section: 10.3 Testing the Fix on a Temporary Copy
# Run on: security-core VM 220 (root)
# Script 5 of chapter 10 in this part

cat > /tmp/test_step330_29f.py <<'PY'
import importlib.util
import json
import os
import tempfile
from pathlib import Path
from unittest.mock import patch

spec = importlib.util.spec_from_file_location(
    "collector_step330_29f",
    "/tmp/collector_step330_29e.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-29f-") as tmp:
    root = Path(tmp)
    c.STATE_FILE = root / "state.json"

    old = {"inode": 100, "offset": 200}
    new = {"inode": 300, "offset": 400}

    c.save_state(old["inode"], old["offset"])

    # 1. os.replace failure, followed by retry.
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
            raise AssertionError("replace failure not propagated")

    assert json.loads(c.STATE_FILE.read_text()) == old
    assert list(root.glob(".state-*")) == []
    print("PASS: replace failure preserves old state")

    c.save_state(new["inode"], new["offset"])
    assert json.loads(c.STATE_FILE.read_text()) == new
    print("PASS: retry after replace failure")

    # 2. File fsync failure, followed by retry.
    c.save_state(old["inode"], old["offset"])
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
            raise AssertionError("fsync failure not propagated")

    assert json.loads(c.STATE_FILE.read_text()) == old
    assert list(root.glob(".state-*")) == []
    print("PASS: fsync failure preserves old state")

    c.save_state(new["inode"], new["offset"])
    assert json.loads(c.STATE_FILE.read_text()) == new
    print("PASS: retry after fsync failure")

print("PASS: STEP330-29F ALL TESTS")
PY

python3 /tmp/test_step330_29f.py
