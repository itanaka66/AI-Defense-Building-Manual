# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 11: Validating the Read Position at Startup
# Section: 11.4 Validating the Read Position
# Run on: security-core VM 220 (root)
# Script 5 of chapter 11 in this part

cat > /tmp/test_step330_offset.py <<'PY'
import importlib.util
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "collector_test",
    "/tmp/wazuh-collector-step330-test.py",
)
collector = importlib.util.module_from_spec(spec)
spec.loader.exec_module(collector)

def expect_rejection(label, state):
    try:
        handle, inode = collector.open_initial_file(state)
    except RuntimeError as error:
        print(f"PASS: {label}: {error}")
    else:
        handle.close()
        raise AssertionError(f"FAIL: {label}: unsafe resume accepted")

with tempfile.TemporaryDirectory(prefix="step330-offset-") as tmp:
    root = Path(tmp)
    alert_dir = root / "alerts"
    rotated_dir = alert_dir / "2026" / "Nov"
    rotated_dir.mkdir(parents=True)

    current = alert_dir / "alerts.json"
    current.write_bytes(b'{"current":true}\n')

    collector.ALERT_FILE = current
    collector.ALERT_DIR = alert_dir
    collector.STATE_FILE = root / "state" / "state.json"

    current_inode = current.stat().st_ino
    current_size = current.stat().st_size

    # 1. Current file: valid offset
    handle, inode = collector.open_initial_file(
        (current_inode, 3)
    )
    assert inode == current_inode
    assert handle.tell() == 3
    handle.close()
    print("PASS: current file valid offset")

    # 2. Current file: oversized offset
    expect_rejection(
        "current file oversized offset",
        (current_inode, current_size + 100),
    )

    # 3. Rotated file: valid offset
    rotated = rotated_dir / "ossec-alerts-old.json"
    rotated.write_bytes(b'{"previous":true}\n')
    rotated_inode = rotated.stat().st_ino

    handle, inode = collector.open_initial_file(
        (rotated_inode, 5)
    )
    assert inode == rotated_inode
    assert handle.tell() == 5
    handle.close()
    print("PASS: rotated file valid offset")

    # 4. Rotated file: oversized offset
    rotated_size = rotated.stat().st_size
    expect_rejection(
        "rotated file oversized offset",
        (rotated_inode, rotated_size + 100),
    )

    # 5. Missing inode
    expect_rejection(
        "missing inode",
        (9223372036854775807, 0),
    )

print("PASS: all offset safety tests completed")
PY

python3 /tmp/test_step330_offset.py
