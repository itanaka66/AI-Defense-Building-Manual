# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 7: Making the State File and inode Handling Strict
# Section: 7.2 Validating the Values in the State File
# Run on: security-core VM 220 (root)
# Script 6 of chapter 7 in this part

python3 - <<'PY'
import importlib.util
import tempfile
import json
from pathlib import Path

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

with tempfile.TemporaryDirectory() as directory:
    state_file = Path(directory) / "state.json"
    module.STATE_FILE = state_file

    state_file.write_text(
        json.dumps({"inode": 12345, "offset": 67890}),
        encoding="utf-8",
    )
    assert module.load_state() == (12345, 67890)

    print("VALID STATE: PASS")

    invalid_states = [
        {"inode": True, "offset": 10},
        {"inode": 12345, "offset": False},
        {"inode": -1, "offset": 10},
        {"inode": 12345, "offset": -1},
        {"inode": "invalid", "offset": 10},
        {"inode": 12345, "offset": 2**63},
        [],
        None,
    ]

    for invalid in invalid_states:
        state_file.write_text(json.dumps(invalid), encoding="utf-8")
        try:
            module.load_state()
        except RuntimeError:
            continue
        raise AssertionError(f"Invalid state accepted: {invalid!r}")

    print("INVALID STATE REJECTION: PASS")

    state_file.unlink()
    assert module.load_state() is None
    print("MISSING STATE HANDLING: PASS")

print("LOAD_STATE VALIDATION: PASS")
PY
