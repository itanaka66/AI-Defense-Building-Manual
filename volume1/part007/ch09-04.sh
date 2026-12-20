# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 9: Failures When Saving the State, and a File Descriptor Fix
# Section: 9.4 Testing the Fix on a Temporary Copy
# Run on: security-core VM 220 (root)
# Script 4 of chapter 9 in this part

cat > /tmp/test_step330_28d.py <<'PY'
import importlib.util
import os
import tempfile
from pathlib import Path
from unittest.mock import patch

source = Path("/usr/local/lib/wazuh-collector/collector.py")
patched = Path("/tmp/collector_step330_28d.py")

code = source.read_text(encoding="utf-8")

old = '''        os.fchmod(fd, 0o600)

        with os.fdopen(fd, "w", encoding="utf-8") as output:
            json.dump(
                {"inode": inode, "offset": offset},
                output,
            )
            output.flush()
            os.fsync(output.fileno())
'''

new = '''        with os.fdopen(fd, "w", encoding="utf-8") as output:
            os.fchmod(output.fileno(), 0o600)
            json.dump(
                {"inode": inode, "offset": offset},
                output,
            )
            output.flush()
            os.fsync(output.fileno())
'''

assert code.count(old) == 1, "Target code block mismatch"
patched.write_text(code.replace(old, new), encoding="utf-8")

spec = importlib.util.spec_from_file_location(
    "collector_step330_28d",
    patched,
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

with tempfile.TemporaryDirectory(prefix="step330-28d-") as tmp:
    c.STATE_FILE = Path(tmp) / "state.json"

    before = set(os.listdir("/proc/self/fd"))

    with patch.object(
        c.os,
        "fchmod",
        side_effect=OSError("simulated fchmod failure"),
    ):
        try:
            c.save_state(12345, 67890)
        except OSError:
            pass
        else:
            raise AssertionError("fchmod failure was not propagated")

    after = set(os.listdir("/proc/self/fd"))

    assert before == after, (
        f"FD leak detected: before={before}, after={after}"
    )
    assert list(Path(tmp).glob(".state-*")) == []

    print("PASS: no FD leak after fchmod failure")
    print("PASS: temporary file removed")

    c.save_state(12345, 67890)
    assert c.STATE_FILE.stat().st_mode & 0o777 == 0o600
    print("PASS: normal save and mode 600")

print("PASS: STEP330-28D ALL TESTS")
PY

python3 /tmp/test_step330_28d.py
