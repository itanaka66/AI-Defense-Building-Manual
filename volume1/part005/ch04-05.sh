# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 4: Failure-Case Tests Using run()
# Section: 4.2 Recovering from a stat() Failure
# Run on: security-core VM 220 (root)
# Script 5 of chapter 4 in this part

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
    def __init__(self, inode):
        self.st_ino = inode


class FakePath:
    def __init__(self):
        self.calls = 0

    def stat(self):
        self.calls += 1
        if self.calls == 1:
            raise PermissionError("temporary failure")
        return FakeStat(22222)


class FakeHandle:
    def __init__(self):
        self.position = 37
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
new_handle = FakeHandle()
saved_states = []
statuses = iter(["incomplete", "incomplete"])

module.ALERT_FILE = path
module.load_state = lambda: None
module.open_initial_file = lambda state: (old_handle, 11111)
module.read_alert_line = lambda *args, **kwargs: (
    next(statuses), None, False
)
module.safe_open_current_alert_file = lambda: (
    new_handle,
    FakeStat(22222),
)
module.save_state = lambda inode, offset: saved_states.append(
    (inode, offset)
)


def stop_sleep(_):
    if path.calls == 2:
        raise StopTest()


module.time.sleep = stop_sleep

try:
    module.run()
except StopTest:
    pass

checks = {
    "stat retry": path.calls == 2,
    "old offset restored": old_handle.seek_calls == [37],
    "old handle closed": old_handle.closed,
    "new handle closed": new_handle.closed,
    "new state saved": saved_states == [(22222, 0)],
}

for name, passed in checks.items():
    print(f"{name}: {'PASS' if passed else 'FAIL'}")

if not all(checks.values()):
    raise SystemExit(1)
PY
