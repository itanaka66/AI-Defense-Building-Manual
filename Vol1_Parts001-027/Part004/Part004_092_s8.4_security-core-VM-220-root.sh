python3 - <<'PY'
import importlib.util
import json
import os
import tempfile
from pathlib import Path

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

with tempfile.TemporaryDirectory() as directory:
    state_file = Path(directory) / "state.json"
    module.STATE_FILE = state_file

    module.save_state(12345, 67890)

    assert state_file.exists()
    assert module.load_state() == (12345, 67890)
    print("STATE SAVE/LOAD: PASS")

    mode = os.stat(state_file).st_mode & 0o777
    assert mode == 0o600, oct(mode)
    print("STATE PERMISSION 0600: PASS")

    before = json.loads(state_file.read_text())
    module.save_state(12346, 67891)
    after = json.loads(state_file.read_text())

    assert before != after
    assert after == {"inode": 12346, "offset": 67891}
    print("ATOMIC STATE REPLACEMENT: PASS")

    invalid_states = [
        [],
        {"inode": True, "offset": 0},
        {"inode": 123, "offset": -1},
        {"inode": "invalid", "offset": 0},
    ]

    for invalid in invalid_states:
        state_file.write_text(json.dumps(invalid))
        try:
            module.load_state()
        except RuntimeError:
            pass
        else:
            raise AssertionError(f"Invalid state accepted: {invalid}")

    print("INVALID STATE REJECTION: PASS")

print("STATE MANAGEMENT TESTS: PASS")
PY
