# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 4: Isolated Tests Using the Production Code
# Section: 4.1 Resuming and Refusing at Startup
# Run on: security-core VM 220 (root)
# Script 1 of chapter 4 in this part

python3 - <<'PY'
import importlib.util
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "collector_rotation_test",
    "/usr/local/lib/wazuh-collector/collector.py",
)
collector = importlib.util.module_from_spec(spec)
spec.loader.exec_module(collector)


def setup():
    tmp = tempfile.TemporaryDirectory(prefix="step330-22e-")
    root = Path(tmp.name)
    current = root / "alerts.json"
    current.write_bytes(b"new-file-data")

    collector.ALERT_FILE = current
    collector.ALERT_DIR = root
    collector.STATE_FILE = root / "state.json"

    return tmp, root, current


def expect_refusal(state, label):
    try:
        handle, _ = collector.open_initial_file(state)
    except RuntimeError:
        print(f"PASS: {label}")
        return
    else:
        handle.close()
        raise AssertionError(f"FAIL: {label} was accepted")


# 1. Current file resume
tmp, root, current = setup()
try:
    inode = current.stat().st_ino
    handle, active_inode = collector.open_initial_file((inode, 4))
    assert active_inode == inode
    assert handle.tell() == 4
    assert handle.read() == b"file-data"
    handle.close()
    print("PASS: current file resume")
finally:
    tmp.cleanup()


# 2. Previous rotated file resume
tmp, root, current = setup()
try:
    old_dir = root / "archive" / "2026"
    old_dir.mkdir(parents=True)
    old_file = old_dir / "alerts-old.json"
    old_file.write_bytes(b"old-file-data")

    old_inode = old_file.stat().st_ino
    handle, active_inode = collector.open_initial_file((old_inode, 4))
    assert active_inode == old_inode
    assert handle.tell() == 4
    assert handle.read() == b"file-data"
    handle.close()
    print("PASS: previous rotated file resume")
finally:
    tmp.cleanup()


# 3. Previous inode missing
tmp, root, current = setup()
try:
    expect_refusal((999999999, 0), "missing previous inode refused")
finally:
    tmp.cleanup()


# 4. Current file offset exceeds size
tmp, root, current = setup()
try:
    expect_refusal(
        (current.stat().st_ino, current.stat().st_size + 1),
        "current file oversized offset refused",
    )
finally:
    tmp.cleanup()


# 5. Previous rotated file offset exceeds size
tmp, root, current = setup()
try:
    old_dir = root / "archive"
    old_dir.mkdir()
    old_file = old_dir / "alerts-old.json"
    old_file.write_bytes(b"old-data")

    expect_refusal(
        (old_file.stat().st_ino, old_file.stat().st_size + 1),
        "rotated file oversized offset refused",
    )
finally:
    tmp.cleanup()


print("PASS: STEP330-22E ALL TESTS")
PY
