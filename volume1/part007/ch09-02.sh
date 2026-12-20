# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 9: Failures When Saving the State, and a File Descriptor Fix
# Section: 9.2 Checking That File Descriptors Are Released
# Run on: security-core VM 220 (root)
# Script 2 of chapter 9 in this part

cat > /tmp/test_step330_28c.py <<'PY'
import importlib.util
import os
import tempfile
from pathlib import Path
from unittest.mock import patch

spec = importlib.util.spec_from_file_location(
    "collector_step330_28c",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-28c-") as tmp:
    c.STATE_FILE = Path(tmp) / "state.json"

    original_mkstemp = tempfile.mkstemp
    captured = {}

    def capture_mkstemp(*args, **kwargs):
        fd, path = original_mkstemp(*args, **kwargs)
        captured["fd"] = fd
        captured["path"] = path
        return fd, path

    with patch.object(c.tempfile, "mkstemp", capture_mkstemp):
        with patch.object(
            c.os,
            "fchmod",
            side_effect=OSError("simulated fchmod failure"),
        ):
            try:
                c.save_state(12345, 67890)
            except OSError:
                pass
            else:
                raise AssertionError("fchmod failure was not propagated")

    # Check whether the descriptor was closed.
    try:
        os.fstat(captured["fd"])
    except OSError:
        print("PASS: descriptor closed after fchmod failure")
    else:
        os.close(captured["fd"])
        print("FAIL: descriptor leaked after fchmod failure")

    assert not Path(captured["path"]).exists()
    print("PASS: temporary file removed after fchmod failure")

print("PASS: STEP330-28C TEST COMPLETED")
PY

python3 /tmp/test_step330_28c.py
