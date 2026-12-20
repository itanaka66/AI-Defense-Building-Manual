# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 9: Failures When Saving the State, and a File Descriptor Fix
# Section: 9.7 Checks After Deploying
# Run on: security-core VM 220 (root)
# Script 9 of chapter 9 in this part

cat > /tmp/test_step330_28i.py <<'PY'
import importlib.util
import os
import tempfile
from pathlib import Path
from unittest.mock import patch

spec = importlib.util.spec_from_file_location(
    "collector_step330_28i",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-28i-") as tmp:
    c.STATE_FILE = Path(tmp) / "state.json"

    c.save_state(12345, 67890)
    assert c.STATE_FILE.stat().st_mode & 0o777 == 0o600
    print("PASS: production save_state normal operation")

    before = set(os.listdir("/proc/self/fd"))

    with patch.object(
        c.os,
        "fchmod",
        side_effect=OSError("simulated fchmod failure"),
    ):
        try:
            c.save_state(12346, 67891)
        except OSError:
            pass
        else:
            raise AssertionError("Expected fchmod failure")

    after = set(os.listdir("/proc/self/fd"))

    assert before == after, (before, after)
    assert list(Path(tmp).glob(".state-*")) == []
    print("PASS: production save_state FD cleanup")
    print("PASS: temporary file cleanup")

print("PASS: STEP330-28I ALL TESTS")
PY

python3 /tmp/test_step330_28i.py
