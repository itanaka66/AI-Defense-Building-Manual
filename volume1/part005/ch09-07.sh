# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 9: Fixing the Startup Processing
# Section: 9.4 Regression Tests for Startup
# Run on: security-core VM 220 (root)
# Script 7 of chapter 9 in this part

python3 - <<'PY'
import importlib.util
import tempfile
from pathlib import Path
from unittest.mock import patch

spec = importlib.util.spec_from_file_location(
    "collector_test",
    "/tmp/wazuh-collector-hardening-test.py",
)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

with tempfile.TemporaryDirectory() as tmp:
    directory = Path(tmp)
    current = directory / "alerts.json"
    current.write_bytes(b"current-event\n")

    rotated = directory / "ossec-alerts-18.json"
    rotated.write_bytes(b"old-event\n")

    m.ALERT_DIR = directory
    m.ALERT_FILE = current
    m.save_state = lambda inode, offset: None

    current_inode = current.stat().st_ino
    rotated_inode = rotated.stat().st_ino

    # Test 1: same inode resumes without directory enumeration.
    with patch.object(
        m.os,
        "scandir",
        side_effect=AssertionError("unexpected directory scan"),
    ):
        handle, inode = m.open_initial_file((current_inode, 3))
        try:
            assert inode == current_inode
            assert handle.tell() == 3
        finally:
            handle.close()
    print("PASS: same inode resumes without directory scan")

    # Test 2: previous rotated inode is located and resumed.
    handle, inode = m.open_initial_file((rotated_inode, 4))
    try:
        assert inode == rotated_inode
        assert Path(handle.name) == rotated
        assert handle.tell() == 4
    finally:
        handle.close()
    print("PASS: previous rotated file resumes at saved offset")

    # Test 3: denied directory scan must fail closed.
    with patch.object(
        m.os,
        "scandir",
        side_effect=PermissionError("test permission denial"),
    ):
        try:
            m.open_initial_file((999999999, 7))
        except RuntimeError as error:
            assert "refusing unsafe resume" in str(error)
        else:
            raise AssertionError("unsafe fallback was not rejected")
    print("PASS: inaccessible previous inode is rejected")

print("ALL STEP324-22 TESTS PASSED")
PY
