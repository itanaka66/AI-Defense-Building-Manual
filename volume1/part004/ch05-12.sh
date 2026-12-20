# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 5: Not Leaving Data Unread at Rotation
# Section: 5.5 Integration Test for Rotation
# Run on: security-core VM 220 (root)
# Script 12 of chapter 5 in this part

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

    old_path.write_bytes(b'{"unfinished":')
    new_path.write_bytes(b"")

    old_handle = old_path.open("rb")
    old_inode = old_path.stat().st_ino
    new_inode = new_path.stat().st_ino

    assert old_inode != new_inode

    saved_states = []
    warnings = []

    module.ALERT_FILE = new_path
    module.load_state = lambda: None
    module.open_initial_file = lambda state: (old_handle, old_inode)
    module.save_state = lambda inode, offset: saved_states.append(
        (inode, offset)
    )
    module.logging.warning = lambda message, *args: warnings.append(message)

    def stop_after_switch(seconds):
        raise StopTest()

    original_sleep = module.time.sleep
    module.time.sleep = stop_after_switch

    try:
        try:
            module.run()
        except StopTest:
            pass
    finally:
        module.time.sleep = original_sleep

    assert saved_states == [(new_inode, 0)], saved_states
    assert "Incomplete alert line discarded at rotation" in warnings
    assert old_handle.closed

    print("INCOMPLETE LINE ROTATION: PASS")
    print("NEW INODE STATE SAVED: PASS")
    print("NEW FILE OFFSET ZERO: PASS")
    print("OLD FILE HANDLE CLOSED: PASS")
    print("ALL ROTATION TESTS PASSED")
PY
