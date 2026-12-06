cat > /tmp/test_step330_baseline.py <<'PY'
import importlib.util
import tempfile
from pathlib import Path
from unittest.mock import patch

source = "/tmp/wazuh-collector-step330-test.py"

spec = importlib.util.spec_from_file_location("collector_test", source)
collector = importlib.util.module_from_spec(spec)
spec.loader.exec_module(collector)

with tempfile.TemporaryDirectory(prefix="step330-") as tmp:
    root = Path(tmp)
    alert_dir = root / "alerts"
    alert_dir.mkdir()

    alert_file = alert_dir / "alerts.json"
    alert_file.write_bytes(b'{"test":"event"}\n')

    collector.ALERT_FILE = alert_file
    collector.ALERT_DIR = alert_dir
    collector.STATE_FILE = root / "state" / "state.json"

    actual_inode = alert_file.stat().st_ino
    actual_size = alert_file.stat().st_size

    # Test 1: normal resume
    handle, inode = collector.open_initial_file((actual_inode, 0))
    assert inode == actual_inode
    assert handle.tell() == 0
    handle.close()
    print("PASS: normal resume")

    # Test 2: offset larger than file size
    handle, inode = collector.open_initial_file(
        (actual_inode, actual_size + 100)
    )
    observed_offset = handle.tell()
    handle.close()

    print(
        "BASELINE:",
        f"saved_offset={actual_size + 100}",
        f"actual_size={actual_size}",
        f"resumed_offset={observed_offset}",
    )

    if observed_offset == actual_size:
        print("CONFIRMED: current code silently clamps oversized offset")
    else:
        raise AssertionError("Unexpected offset behavior")

    # Test 3: missing previous inode must fail closed
    try:
        collector.open_initial_file((9223372036854775807, 0))
    except RuntimeError as error:
        print("PASS: missing inode fails closed:", str(error))
    else:
        raise AssertionError("Missing inode was not rejected")

    # Test 4: traversal error must propagate
    with patch.object(
        collector.os,
        "scandir",
        side_effect=PermissionError("test permission failure"),
    ):
        try:
            collector.find_inode_file(9223372036854775807)
        except PermissionError:
            print("PASS: traversal PermissionError propagates")
        else:
            raise AssertionError("Traversal error was swallowed")

print("PASS: baseline tests completed")
PY

python3 /tmp/test_step330_baseline.py
