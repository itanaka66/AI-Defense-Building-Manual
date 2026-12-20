# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 7: Making the State File and inode Handling Strict
# Section: 7.5 Checking the inode Fix
# Run on: security-core VM 220 (root)
# Script 17 of chapter 7 in this part

python3 - <<'PY'
import importlib.util
import tempfile
from pathlib import Path


class StopTest(Exception):
    pass


path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


def test_rotation(mode):
    with tempfile.TemporaryDirectory() as directory:
        root = Path(directory)
        alert_dir = root / "alerts"
        alert_dir.mkdir()
        alert_file = alert_dir / "alerts.json"

        alert_file.write_bytes(
            b"partial" if mode == "incomplete" else b""
        )

        module.ALERT_DIR = alert_dir
        module.ALERT_FILE = alert_file

        initial_inode = alert_file.stat().st_ino
        module.load_state = lambda: (initial_inode, 0)

        saved_states = []
        module.save_state = lambda inode, offset: (
            saved_states.append((inode, offset))
        )

        sleep_count = 0

        def controlled_sleep(_seconds):
            nonlocal sleep_count
            sleep_count += 1

            if sleep_count == 1:
                alert_file.rename(alert_dir / "alerts.json.1")
                alert_file.write_bytes(b"new-alert\n")
                return

            raise StopTest()

        module.time.sleep = controlled_sleep

        try:
            module.run()
        except StopTest:
            pass
        else:
            raise AssertionError("Collector did not reach test stop")

        new_inode = alert_file.stat().st_ino

        assert saved_states, "No state was saved"
        assert saved_states[0] == (new_inode, 0), saved_states

        print(f"{mode.upper()} ROTATION: PASS")
        print(f"{mode.upper()} STATE INODE MATCH: PASS")


test_rotation("eof")
test_rotation("incomplete")

print("ROTATION INTEGRATION TESTS: PASS")
PY
