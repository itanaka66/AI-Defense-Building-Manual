# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 10: Adding Validation of the Values Saved
# Section: 10.2 Reproducing the Problem
# Run on: security-core VM 220 (root)
# Script 3 of chapter 10 in this part

cat > /tmp/test_step330_29d.py <<'PY'
import importlib.util
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "collector_step330_29d",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-29d-") as tmp:
    root = Path(tmp)
    c.STATE_FILE = root / "state.json"

    c.save_state(123, 456)
    print("baseline:", c.load_state())

    for name, inode, offset in [
        ("negative_inode", -1, 456),
        ("boolean_inode", True, 456),
        ("negative_offset", 123, -1),
        ("boolean_offset", 123, True),
        ("string_inode", "123", 456),
    ]:
        try:
            c.save_state(inode, offset)
            print(name, "SAVED", "state=", c.STATE_FILE.read_text())
        except Exception as error:
            print(name, "REJECTED", type(error).__name__)

    print("temporary_files:", list(root.glob(".state-*")))

print("STEP330-29D REPRODUCTION COMPLETED")
PY

python3 /tmp/test_step330_29d.py
