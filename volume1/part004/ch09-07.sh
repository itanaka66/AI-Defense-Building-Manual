# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 9: Exception Handling for File Operations and Final Checks
# Section: 9.2 Fixing How Rotated Files Are Opened
# Run on: security-core VM 220 (root)
# Script 7 of chapter 9 in this part

python3 - <<'PY'
import importlib.util
from pathlib import Path

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

class FakeHandle:
    def __init__(self):
        self.closed = False

    def fileno(self):
        return 123

    def close(self):
        self.closed = True

handle = FakeHandle()
old_path = Path("/tmp/fake-rotated-alerts.json")

original_find = module.find_inode_file
original_open = Path.open
original_fstat = module.os.fstat

try:
    module.find_inode_file = lambda inode: old_path

    def fake_open(self, *args, **kwargs):
        if self == old_path:
            return handle
        raise AssertionError("Unexpected file open")

    def fake_fstat(fd):
        raise OSError("simulated fstat failure")

    Path.open = fake_open
    module.os.fstat = fake_fstat

    try:
        module.open_initial_file((12345, 100))
        raise AssertionError("Expected OSError was not raised")
    except OSError as error:
        assert str(error) == "simulated fstat failure"

    assert handle.closed

    print("FSTAT FAILURE PROPAGATION: PASS")
    print("FILE HANDLE CLOSED: PASS")

finally:
    module.find_inode_file = original_find
    Path.open = original_open
    module.os.fstat = original_fstat
PY
