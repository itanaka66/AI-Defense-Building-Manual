# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 3: A Size Limit per Line
# Section: 3.3 A Reading Function with a Size Limit
# Run on: security-core VM 220 (root)
# Script 5 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

marker = "\ndef process_line(connection, line):\n"

if source.count(marker) != 1:
    raise SystemExit("ERROR: process_line insertion point not unique")

helper = '''

def read_alert_line(handle, discarding=False):
    """
    Read one bounded alert line.

    Returns:
        ("line", bytes, False)
        ("incomplete", None, False)
        ("oversized", None, False)
        ("eof", None, False)
        ("discarding", None, True)
    """
    if discarding:
        chunk = handle.readline(READ_CHUNK_BYTES)

        if not chunk:
            return "discarding", None, True

        if chunk.endswith(b"\\\\n"):
            return "oversized", None, False

        return "discarding", None, True

    line = handle.readline(MAX_ALERT_LINE_BYTES + 1)

    if not line:
        return "eof", None, False

    if line.endswith(b"\\\\n"):
        if len(line) > MAX_ALERT_LINE_BYTES:
            return "oversized", None, False
        return "line", line, False

    if len(line) <= MAX_ALERT_LINE_BYTES:
        return "incomplete", None, False

    chunk = handle.readline(READ_CHUNK_BYTES)

    if not chunk:
        return "discarding", None, True

    if chunk.endswith(b"\\\\n"):
        return "oversized", None, False

    return "discarding", None, True

'''

updated = source.replace(marker, helper + marker, 1)
path.write_text(updated, encoding="utf-8")

print("Bounded reader added to test copy")
PY

python3 -m py_compile /tmp/wazuh-collector-hardening-test.py \
  && echo "Python syntax: PASS"
