# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 1: Deploying Read Position Validation to Production
# Section: 1.1 Releasing the File on Abnormal Exit
# Run on: security-core VM 220 (root)
# Script 1 of chapter 1 in this part

cat > /tmp/test_step330_cleanup.py <<'PY'
import importlib.util
import os
import tempfile
from pathlib import Path
from unittest.mock import patch

spec = importlib.util.spec_from_file_location(
    "collector_test",
    "/tmp/wazuh-collector-step330-test.py",
)
collector = importlib.util.module_from_spec(spec)
spec.loader.exec_module(collector)

with tempfile.TemporaryDirectory(prefix="step330-cleanup-") as tmp:
    root = Path(tmp)
    alert_dir = root / "alerts"
    alert_dir.mkdir()

    current = alert_dir / "alerts.json"
    impostor = alert_dir / "impostor.json"
    current.write_bytes(b'{"current":true}\n')
    impostor.write_bytes(b'{"impostor":true}\n')

    collector.ALERT_FILE = current
    collector.ALERT_DIR = alert_dir
    collector.STATE_FILE = root / "state" / "state.json"
    collector.STATE_FILE.parent.mkdir()

    sentinel = b'{"inode":123,"offset":456}\n'
    collector.STATE_FILE.write_bytes(sentinel)

    wrong_inode = impostor.stat().st_ino + 1
    before = len(os.listdir("/proc/self/fd"))

    with patch.object(
        collector,
        "find_inode_file",
        return_value=impostor,
    ):
        try:
            collector.open_initial_file((wrong_inode, 0))
        except RuntimeError:
            pass
        else:
            raise AssertionError("Expected inode mismatch rejection")

    after = len(os.listdir("/proc/self/fd"))

    assert after == before, (before, after)
    print("PASS: no file descriptor leak")

    assert collector.STATE_FILE.read_bytes() == sentinel
    print("PASS: existing state file unchanged")

print("PASS: cleanup tests completed")
PY

python3 /tmp/test_step330_cleanup.py
