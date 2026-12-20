# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 8: State File Anomalies
# Section: 8.2 Anomalies When Restoring the inode and Position
# Run on: security-core VM 220 (root)
# Script 2 of chapter 8 in this part

cat > /tmp/test_step330_27c.py <<'PY'
import importlib.util
import json
import tempfile
from pathlib import Path
from unittest.mock import patch

spec = importlib.util.spec_from_file_location(
    "collector_step330_27c",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-27c-") as tmp:
    root = Path(tmp)
    current = root / "alerts.json"
    state = root / "state.json"

    current.write_bytes(b'{"id":"one"}\n{"id":"two"}\n')

    c.ALERT_FILE = current
    c.ALERT_DIR = root
    c.STATE_FILE = state

    inode = current.stat().st_ino
    size = current.stat().st_size

    # 1. Valid current inode and offset.
    handle, active_inode = c.open_initial_file((inode, 0))
    assert active_inode == inode
    assert handle.tell() == 0
    assert handle.readline() == b'{"id":"one"}\n'
    handle.close()
    print("PASS: valid current inode resumed")

    # 2. Missing previous inode must be refused.
    try:
        c.open_initial_file((inode + 999999, 0))
    except RuntimeError as error:
        assert "cannot be located" in str(error)
    else:
        raise AssertionError("Missing inode was accepted")
    print("PASS: missing previous inode refused")

    # 3. Current file offset beyond EOF must be refused.
    try:
        c.open_initial_file((inode, size + 1))
    except RuntimeError as error:
        assert "exceeds current" in str(error)
    else:
        raise AssertionError("Oversized current offset accepted")
    print("PASS: current offset beyond EOF refused")

    # 4. Different inode with no matching old file must be refused.
    other = root / "other.json"
    other.write_bytes(b'{"id":"other"}\n')
    other_inode = other.stat().st_ino

    try:
        c.open_initial_file((other_inode + 999999, 0))
    except RuntimeError:
        pass
    else:
        raise AssertionError("Unverified inode accepted")
    print("PASS: unverified inode refused")

    # 5. Traversal permission error must propagate.
    original_scandir = c.os.scandir

    def failing_scandir(path):
        if Path(path) == root:
            raise PermissionError("simulated traversal failure")
        return original_scandir(path)

    with patch.object(c.os, "scandir", failing_scandir):
        try:
            c.find_inode_file(999999999)
        except PermissionError:
            pass
        else:
            raise AssertionError("Traversal error was swallowed")

    print("PASS: traversal permission error propagated")

print("PASS: STEP330-27C ALL TESTS")
PY

python3 /tmp/test_step330_27c.py
