# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 4: Failure-Case Tests Using run()
# Section: 4.3 When the New File Cannot Be Opened
# Run on: security-core VM 220 (root)
# Script 7 of chapter 4 in this part

python3 - <<'PY'
import importlib.util

spec = importlib.util.spec_from_file_location(
    "collector_test",
    "/tmp/wazuh-collector-hardening-test.py",
)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class StopTest(Exception):
    pass


class FakeStat:
    st_ino = 22222


class FakePath:
    def stat(self):
        return FakeStat()


class FakeHandle:
    def __init__(self):
        self.position = 41
        self.seek_calls = []
        self.closed = False

    def tell(self):
        return self.position

    def seek(self, position):
        self.seek_calls.append(position)
        self.position = position

    def close(self):
        self.closed = True


path = FakePath()
old_handle = FakeHandle()
saved_states = []
open_calls = 0
retry_state = {}


def fake_open():
    global open_calls
    open_calls += 1
    return None, None


module.ALERT_FILE = path
module.load_state = lambda: None
module.open_initial_file = lambda state: (old_handle, 11111)
module.read_alert_line = lambda *args, **kwargs: (
    "incomplete", None, False
)
module.safe_open_current_alert_file = fake_open
module.save_state = lambda *args: saved_states.append(args)


def stop_sleep(_):
    retry_state["handle_open"] = not old_handle.closed
    retry_state["position"] = old_handle.position
    raise StopTest()


module.time.sleep = stop_sleep

try:
    module.run()
except StopTest:
    pass

checks = {
    "open attempted": open_calls == 1,
    "old handle open during retry": retry_state.get("handle_open") is True,
    "old offset restored during retry": retry_state.get("position") == 41,
    "state not modified": saved_states == [],
    "handle closed during final cleanup": old_handle.closed,
}

for name, passed in checks.items():
    print(f"{name}: {'PASS' if passed else 'FAIL'}")

if not all(checks.values()):
    raise SystemExit(1)
PY
