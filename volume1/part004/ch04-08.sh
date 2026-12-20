# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 4: Building It into the Reading Loop
# Section: 4.3 Testing with the DB Down
# Run on: security-core VM 220 (root)
# Script 8 of chapter 4 in this part

python3 - <<'PY'
import importlib.util
import io

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

module.MAX_ALERT_LINE_BYTES = 16
module.READ_CHUNK_BYTES = 8

payload = b"X" * 40 + b"\n" + b'{"ok":1}\n'

class TrackingBuffer(io.BytesIO):
    final_position = None

    def close(self):
        self.final_position = self.tell()
        super().close()

handle = TrackingBuffer(payload)
module.load_state = lambda: None
module.open_initial_file = lambda state: (handle, 123)

connect_attempts = []
saved_states = []

def fake_connect(**kwargs):
    connect_attempts.append(True)
    raise OSError("simulated database outage")

def fake_save_state(inode, offset):
    saved_states.append((inode, offset, len(connect_attempts)))

class StopTest(Exception):
    pass

def fake_sleep(seconds):
    if seconds == 5:
        raise StopTest()

original_connect = module.psycopg.connect
original_sleep = module.time.sleep
original_save_state = module.save_state

module.psycopg.connect = fake_connect
module.time.sleep = fake_sleep
module.save_state = fake_save_state

try:
    try:
        module.run()
    except StopTest:
        pass
finally:
    module.psycopg.connect = original_connect
    module.time.sleep = original_sleep
    module.save_state = original_save_state

assert saved_states == [(123, 41, 0)], saved_states
assert len(connect_attempts) == 1, connect_attempts
assert handle.final_position == 41, handle.final_position

print("OVERSIZED LINE PROCESSED WITHOUT DB: PASS")
print("OFFSET SAVED BEFORE DB CONNECTION: PASS")
print("NORMAL LINE POSITION RESTORED ON DB FAILURE: PASS")
print("PRODUCTION STATE FILE NOT MODIFIED BY TEST: PASS")
print("\nALL DB-OUTAGE TESTS PASSED")
PY
