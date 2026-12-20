# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 10: Adding Validation of the Values Saved
# Section: 10.1 Checking the Boundaries on the Loading Side
# Run on: security-core VM 220 (root)
# Script 1 of chapter 10 in this part

cat > /tmp/test_step330_29b.py <<'PY'
import importlib.util
import json
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "collector_step330_29b",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-29b-") as tmp:
    c.STATE_FILE = Path(tmp) / "state.json"

    cases = [
        ("valid", 123, 456, True),
        ("inode_zero", 0, 456, False),
        ("inode_negative", -1, 456, False),
        ("inode_bool", True, 456, False),
        ("offset_negative", 123, -1, False),
        ("offset_bool", 123, False, False),
        ("inode_too_large", 2**63, 456, False),
        ("offset_too_large", 123, 2**63, False),
        ("inode_string", "123", 456, False),
        ("offset_string", 123, "456", False),
        ("inode_none", None, 456, False),
        ("offset_none", 123, None, False),
    ]

    for name, inode, offset, expected_valid in cases:
        c.save_state(inode, offset)

        try:
            loaded = c.load_state()
            actual_valid = loaded is not None
        except RuntimeError:
            loaded = None
            actual_valid = False

        print(
            name,
            "accepted" if actual_valid else "rejected",
            "loaded=", repr(loaded),
        )

        assert actual_valid == expected_valid, (
            name,
            expected_valid,
            actual_valid,
        )

    # Non-JSON-serializable object.
    try:
        c.save_state(object(), 1)
    except TypeError:
        print("PASS: non-serializable inode rejected by JSON")
    else:
        raise AssertionError("non-serializable inode unexpectedly saved")

print("PASS: STEP330-29B ALL TESTS")
PY
