# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 10: Adding Validation of the Values Saved
# Section: 10.6 Checking Behavior with the Production Code
# Run on: security-core VM 220 (root)
# Script 8 of chapter 10 in this part

cat > /tmp/test_step330_29i.py <<'PY'
import importlib.util
import json
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "collector_step330_29i",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-29i-") as tmp:
    root = Path(tmp)
    c.STATE_FILE = root / "state.json"

    # Valid state
    c.save_state(100, 200)
    assert json.loads(c.STATE_FILE.read_text()) == {
        "inode": 100,
        "offset": 200,
    }
    assert (c.STATE_FILE.stat().st_mode & 0o777) == 0o600
    print("PASS: valid state saved with mode 600")

    # Invalid inode and offset values
    invalid_cases = [
        (0, 0),
        (-1, 0),
        (True, 0),
        ("100", 0),
        (None, 0),
        (9223372036854775808, 0),
        (100, -1),
        (100, True),
        (100, "200"),
        (100, None),
        (100, 9223372036854775808),
    ]

    for inode, offset in invalid_cases:
        before = c.STATE_FILE.read_bytes()
        try:
            c.save_state(inode, offset)
        except ValueError:
            pass
        else:
            raise AssertionError(
                f"Invalid state accepted: {inode!r}, {offset!r}"
            )

        assert c.STATE_FILE.read_bytes() == before

    assert json.loads(c.STATE_FILE.read_text()) == {
        "inode": 100,
        "offset": 200,
    }
    assert list(root.iterdir()) == [c.STATE_FILE]
    print("PASS: invalid values rejected; old state preserved; no temp files")

    # Boundary values
    c.save_state(1, 0)
    assert json.loads(c.STATE_FILE.read_text()) == {
        "inode": 1,
        "offset": 0,
    }

    c.save_state(9223372036854775807, 9223372036854775807)
    assert json.loads(c.STATE_FILE.read_text()) == {
        "inode": 9223372036854775807,
        "offset": 9223372036854775807,
    }
    print("PASS: minimum and maximum boundaries")

print("PASS: STEP330-29I ALL TESTS")
PY

python3 /tmp/test_step330_29i.py
