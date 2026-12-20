# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 11: Validating the Read Position at Startup
# Section: 11.6 Checking for an inode Mix-Up
# Run on: security-core VM 220 (root)
# Script 8 of chapter 11 in this part

cat > /tmp/test_step330_inode.py <<'PY'
import importlib.util
import tempfile
from pathlib import Path
from unittest.mock import patch

spec = importlib.util.spec_from_file_location(
    "collector_test",
    "/tmp/wazuh-collector-step330-test.py",
)
collector = importlib.util.module_from_spec(spec)
spec.loader.exec_module(collector)

with tempfile.TemporaryDirectory(prefix="step330-inode-") as tmp:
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

    wrong_inode = impostor.stat().st_ino

    # Return a path whose actual inode differs from the saved inode.
    with patch.object(
        collector,
        "find_inode_file",
        return_value=impostor,
    ):
        try:
            collector.open_initial_file((wrong_inode + 1, 0))
        except RuntimeError as error:
            print("PASS: inode mismatch rejected:", str(error))
        else:
            raise AssertionError("Mismatched inode was accepted")

    # Verify the real inode can still be located normally.
    found = collector.find_inode_file(wrong_inode)
    assert found == impostor
    print("PASS: recursive inode lookup returns matching file")

print("PASS: inode identity tests completed")
PY

python3 /tmp/test_step330_inode.py
