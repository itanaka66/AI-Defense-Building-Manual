# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 6: Comprehensive Tests of Huge Lines and Rotation
# Section: 6.2 Preparing the Test Environment
# Run on: security-core VM 220 (root)
# Script 5 of chapter 6 in this part

python3 - <<'PY'
import tempfile
from pathlib import Path

with tempfile.TemporaryDirectory(prefix="wazuh-rotation-test-") as tmp:
    root = Path(tmp)
    alert_dir = root / "alerts"
    alert_dir.mkdir()

    active = alert_dir / "alerts.json"
    rotated = alert_dir / "alerts.json.1"

    active.write_bytes(b"A" * 1024)
    active.rename(rotated)
    active.write_bytes(b'{"test":"new"}\n')

    assert rotated.exists()
    assert active.exists()
    assert rotated.stat().st_ino != active.stat().st_ino

    print("PASS: temporary log rotation")
    print("PASS: old inode =", rotated.stat().st_ino)
    print("PASS: new inode =", active.stat().st_ino)
    print("PASS: no production files accessed")
PY
