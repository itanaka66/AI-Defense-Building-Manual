# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 4: Failure-Case Tests Using run()
# Section: 4.1 When stat() Fails
# Run on: security-core VM 220 (root)
# Script 2 of chapter 4 in this part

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


class FakeHandle:
    def __init__(self, position):
        self.position = position
        self.seek_calls = []
        self.closed = False

    def tell(self):
        return self.position

    def seek(self, position):
        self.seek_calls.append(position)
        self.position = position

    def close(self):
        self.closed = True


class FakeAlertPath:
    def stat(self):
        raise PermissionError("simulated stat failure")


def test_branch(status, initial_position):
    handle = FakeHandle(initial_position)
    module.ALERT_FILE = FakeAlertPath()

    module.load_state = lambda: None
    module.open_initial_file = lambda state: (handle, 12345)
    module.read_alert_line = lambda *args, **kwargs: (
        status, None, False
    )
    module.save_state = lambda *args: (_ for _ in ()).throw(
        AssertionError("save_state must not be called")
    )

    def stop_sleep(_):
        raise StopTest()

    module.time.sleep = stop_sleep

    try:
        module.run()
    except StopTest:
        pass

    assert handle.closed
    assert handle.position == initial_position

    if status == "incomplete":
        assert handle.seek_calls == [initial_position]
    else:
        assert handle.seek_calls == []

    print(f"{status}: PASS")


test_branch("incomplete", 17)
test_branch("eof", 23)
PY
