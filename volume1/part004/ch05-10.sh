# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 5: Not Leaving Data Unread at Rotation
# Section: 5.4 Reporting EOF While Skipping
# Run on: security-core VM 220 (root)
# Script 10 of chapter 5 in this part

python3 - <<'PY'
import importlib.util
import io

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

module.MAX_ALERT_LINE_BYTES = 16
module.READ_CHUNK_BYTES = 8

# EOF while discarding
handle = io.BytesIO(b"")
assert module.read_alert_line(handle, True)[0] == "eof"

# Oversized line spanning multiple chunks
handle = io.BytesIO(b"abcdefgh\n")
assert module.read_alert_line(handle, True)[0] == "discarding"
assert module.read_alert_line(handle, True)[0] == "oversized"

# Normal line
handle = io.BytesIO(b'{"ok":1}\n')
status, line, _ = module.read_alert_line(handle)
assert status == "line" and line == b'{"ok":1}\n'

# Incomplete line
handle = io.BytesIO(b'{"ok":1}')
assert module.read_alert_line(handle)[0] == "incomplete"

print("DISCARD EOF TEST: PASS")
print("MULTI-CHUNK DISCARD TEST: PASS")
print("NORMAL LINE TEST: PASS")
print("INCOMPLETE LINE TEST: PASS")
print("ALL READER TESTS PASSED")
PY
