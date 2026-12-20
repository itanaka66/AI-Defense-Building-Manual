# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 7: Making the State File and inode Handling Strict
# Section: 7.3 Fixing How the Initial File Is Opened
# Run on: security-core VM 220 (root)
# Script 10 of chapter 7 in this part

python3 - <<'PY'
import importlib.util
import tempfile
import os
from pathlib import Path

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

with tempfile.TemporaryDirectory() as directory:
    root = Path(directory)
    alert_dir = root / "alerts"
    alert_dir.mkdir()
    alert_file = alert_dir / "alerts.json"

    module.ALERT_DIR = alert_dir
    module.ALERT_FILE = alert_file

    saved = []
    module.save_state = lambda inode, offset: saved.append((inode, offset))

    # 1. Initial start
    alert_file.write_bytes(b"first\nsecond\n")
    handle, inode = module.open_initial_file(None)

    actual_inode = os.fstat(handle.fileno()).st_ino
    assert inode == actual_inode
    assert handle.tell() == len(b"first\nsecond\n")
    assert saved == [(actual_inode, len(b"first\nsecond\n"))]
    handle.close()
    print("INITIAL START: PASS")

    # 2. Resume rotated file
    old_file = alert_dir / "alerts.json.1"
    alert_file.rename(old_file)
    alert_file.write_bytes(b"new-alert\n")

    old_inode = old_file.stat().st_ino
    handle, inode = module.open_initial_file((old_inode, 6))

    assert inode == os.fstat(handle.fileno()).st_ino
    assert inode == old_inode
    assert handle.tell() == 6
    handle.close()
    print("ROTATED FILE RESUME: PASS")

    # 3. Previous file missing
    missing_inode = old_inode + 1000000
    handle, inode = module.open_initial_file((missing_inode, 6))

    assert inode == os.fstat(handle.fileno()).st_ino
    assert inode == alert_file.stat().st_ino
    assert handle.tell() == 0
    handle.close()
    print("MISSING OLD FILE FALLBACK: PASS")

print("OPEN_INITIAL_FILE TESTS: PASS")
PY
