# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 8: State File Anomalies
# Section: 8.1 Anomalies When Loading the State
# Run on: security-core VM 220 (root)
# Script 1 of chapter 8 in this part

cat > /tmp/test_step330_27b.py <<'PY'
import importlib.util
import json
import tempfile
from pathlib import Path
from unittest.mock import patch

spec = importlib.util.spec_from_file_location(
    "collector_step330_27b",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-27b-") as tmp:
    state_path = Path(tmp) / "state.json"
    c.STATE_FILE = state_path

    # 1. Valid state.
    state_path.write_text(
        json.dumps({"inode": 12345, "offset": 67890}),
        encoding="utf-8",
    )
    assert c.load_state() == (12345, 67890)
    print("PASS: valid state loaded")

    # 2. Missing state.
    state_path.unlink()
    assert c.load_state() is None
    print("PASS: missing state returns None")

    # 3. Corrupt JSON.
    invalid_documents = [
        "{broken json",
        "[]",
        '"text"',
        "null",
        '{"inode": true, "offset": 10}',
        '{"inode": 123, "offset": false}',
        '{"inode": 0, "offset": 10}',
        '{"inode": 123, "offset": -1}',
        '{"inode": 9223372036854775808, "offset": 10}',
        '{"inode": 123, "offset": 9223372036854775808}',
        '{"inode": "123;DROP", "offset": 10}',
        '{"inode": 123}',
    ]

    for document in invalid_documents:
        state_path.write_text(document, encoding="utf-8")
        try:
            c.load_state()
        except RuntimeError as error:
            assert str(error) == "collector state is invalid"
        else:
            raise AssertionError(
                f"Invalid state accepted: {document!r}"
            )

    print("PASS: malformed and out-of-range states rejected")

    # 4. Simulated permission failure.
    state_path.write_text(
        json.dumps({"inode": 12345, "offset": 67890}),
        encoding="utf-8",
    )
    original_open = Path.open

    def controlled_open(self, *args, **kwargs):
        if self == state_path:
            raise PermissionError("simulated permission failure")
        return original_open(self, *args, **kwargs)

    with patch.object(Path, "open", controlled_open):
        try:
            c.load_state()
        except RuntimeError as error:
            assert str(error) == "collector state is invalid"
        else:
            raise AssertionError("Permission failure was accepted")

    print("PASS: permission failure rejected safely")

print("PASS: STEP330-27B ALL TESTS")
PY

python3 /tmp/test_step330_27b.py
