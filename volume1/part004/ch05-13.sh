# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 5: Not Leaving Data Unread at Rotation
# Section: 5.5 Integration Test for Rotation
# Run on: security-core VM 220 (root)
# Script 13 of chapter 5 in this part

python3 - <<'PY'
import importlib.util
import tempfile
from pathlib import Path

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

class StopTest(Exception):
    pass

with tempfile.TemporaryDirectory() as directory:
    root = Path(directory)
    old_path = root / "old-alerts.json"
    new_path = root / "alerts.json"

    old_path.write_bytes(b"X" * 40)
    new_path.write_bytes(b"")

    old_handle = old_path.open("rb")
    old_inode = old_path.stat().st_ino
    new_inode = new_path.stat().st_ino

    assert old_inode != new_inode

    module.MAX_ALERT_LINE_BYTES = 16
    module.READ_CHUNK_BYTES = 8
    module.ALERT_FILE = new_path
    module.load_state = lambda: None
    module.open_initial_file = lambda state: (old_handle, old_inode)

    saved_states = []
    warnings = []

    module.save_state = lambda inode, offset: saved_states.append(
        (inode, offset)
    )
    module.logging.warning = lambda message, *args: warnings.append(message)

    original_sleep = module.time.sleep

    def controlled_sleep(seconds):
        if saved_states:
            raise StopTest()

    module.time.sleep = controlled_sleep

    try:
        try:
            module.run()
        except StopTest:
            pass
    finally:
        module.time.sleep = original_sleep

    assert saved_states == [(new_inode, 0)], saved_states
    assert "Incomplete oversized line discarded at rotation" in warnings
    assert old_handle.closed

    print("OVERSIZED LINE ROTATION: PASS")
    print("NEW INODE STATE SAVED: PASS")
    print("NEW FILE OFFSET ZERO: PASS")
    print("OLD FILE HANDLE CLOSED: PASS")
    print("ALL OVERSIZED ROTATION TESTS PASSED")
PY
