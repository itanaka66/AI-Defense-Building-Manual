# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 10: Adding Validation of the Values Saved
# Section: 10.3 Testing the Fix on a Temporary Copy
# Run on: security-core VM 220 (root)
# Script 4 of chapter 10 in this part

cat > /tmp/test_step330_29e.py <<'PY'
import importlib.util
import tempfile
from pathlib import Path

source = Path("/usr/local/lib/wazuh-collector/collector.py")
patched = Path("/tmp/collector_step330_29e.py")

code = source.read_text(encoding="utf-8")

old = '''def save_state(inode, offset):
    STATE_FILE.parent.mkdir(parents=True, exist_ok=True)
'''

new = '''def save_state(inode, offset):
    if (
        isinstance(inode, bool)
        or not isinstance(inode, int)
        or not 1 <= inode <= 9223372036854775807
    ):
        raise ValueError("invalid state inode")

    if (
        isinstance(offset, bool)
        or not isinstance(offset, int)
        or not 0 <= offset <= 9223372036854775807
    ):
        raise ValueError("invalid state offset")

    STATE_FILE.parent.mkdir(parents=True, exist_ok=True)
'''

assert code.count(old) == 1
patched.write_text(code.replace(old, new), encoding="utf-8")

spec = importlib.util.spec_from_file_location(
    "collector_step330_29e",
    patched,
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-29e-") as tmp:
    root = Path(tmp)
    c.STATE_FILE = root / "state.json"

    c.save_state(123, 456)
    original = c.STATE_FILE.read_text()
    assert c.load_state() == (123, 456)
    print("PASS: valid integer state")

    invalid = [
        ("negative_inode", -1, 456),
        ("zero_inode", 0, 456),
        ("boolean_inode", True, 456),
        ("string_inode", "123", 456),
        ("none_inode", None, 456),
        ("large_inode", 2**63, 456),
        ("negative_offset", 123, -1),
        ("boolean_offset", 123, False),
        ("string_offset", 123, "456"),
        ("none_offset", 123, None),
        ("large_offset", 123, 2**63),
    ]

    for name, inode, offset in invalid:
        try:
            c.save_state(inode, offset)
        except ValueError:
            pass
        else:
            raise AssertionError(f"{name}: invalid value accepted")

        assert c.STATE_FILE.read_text() == original, (
            f"{name}: existing state changed"
        )
        assert list(root.glob(".state-*")) == [], (
            f"{name}: temporary file remains"
        )
        print("PASS:", name, "rejected; old state preserved")

    c.save_state(1, 0)
    assert c.load_state() == (1, 0)
    c.save_state(2**63 - 1, 2**63 - 1)
    assert c.load_state() == (2**63 - 1, 2**63 - 1)
    print("PASS: integer boundary values")

print("PASS: STEP330-29E ALL TESTS")
PY

python3 /tmp/test_step330_29e.py
