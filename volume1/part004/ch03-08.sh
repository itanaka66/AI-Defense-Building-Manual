# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 3: A Size Limit per Line
# Section: 3.5 Unit Tests for the Reading Function
# Run on: security-core VM 220 (root)
# Script 8 of chapter 3 in this part

python3 - <<'PY'
import importlib.util
import io

path = "/tmp/wazuh-collector-hardening-test.py"

spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

# Set a small limit for testing
module.MAX_ALERT_LINE_BYTES = 16
module.READ_CHUNK_BYTES = 8

read_line = module.read_alert_line

# 1. A normal line
handle = io.BytesIO(b'{"a":1}\n')
status, line, discarding = read_line(handle)
assert status == "line"
assert line == b'{"a":1}\n'
assert discarding is False
print("NORMAL LINE: PASS")

# 2. An incomplete line with no newline
handle = io.BytesIO(b'{"a":1}')
status, line, discarding = read_line(handle)
assert status == "incomplete"
assert line is None
assert discarding is False
handle.seek(0)
assert handle.read() == b'{"a":1}'
print("INCOMPLETE LINE: PASS")

# 3. Discard a line over the limit across multiple chunks
handle = io.BytesIO(b"X" * 40 + b"\n" + b'{"ok":1}\n')
status, line, discarding = read_line(handle)

assert status == "discarding"
assert discarding is True

while status == "discarding":
    status, line, discarding = read_line(handle, discarding=True)

assert status == "oversized"
assert line is None
assert discarding is False
print("OVERSIZED LINE: PASS")

# 4. A normal line right after the oversized line
status, line, discarding = read_line(handle)
assert status == "line"
assert line == b'{"ok":1}\n'
print("LINE AFTER OVERSIZED: PASS")

# 5. EOF
status, line, discarding = read_line(handle)
assert status == "eof"
print("EOF: PASS")

print("\nALL BOUNDED READER TESTS PASSED")
PY
