# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 5: Handling Huge Alert Lines
# Section: 5.1 The Limit and Chunked Reading
# Run on: security-core VM 220 (root)
# Script 1 of chapter 5 in this part

python3 - <<'PY'
import importlib.util
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "collector_step330_24a",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

MAX = c.MAX_ALERT_LINE_BYTES
CHUNK = c.READ_CHUNK_BYTES
valid = b'{"id":"after-oversized"}\n'

with tempfile.TemporaryDirectory(prefix="step330-24a-") as tmp:
    path = Path(tmp) / "alerts.json"

    # Test 1: exactly the configured maximum, including newline.
    path.write_bytes(b"x" * (MAX - 1) + b"\n")
    with path.open("rb") as handle:
        status, line, discarding = c.read_alert_line(handle)
        assert status == "line"
        assert len(line) == MAX
        assert discarding is False
        print("PASS: maximum-size line accepted")

    # Test 2: oversized line followed by a valid line.
    path.write_bytes(b"x" * MAX + b"\n" + valid)
    with path.open("rb") as handle:
        status, line, discarding = c.read_alert_line(handle)
        assert status == "oversized"
        assert line is None
        assert discarding is False

        status, line, discarding = c.read_alert_line(handle)
        assert status == "line"
        assert line == valid
        print("PASS: oversized line rejected; next valid line preserved")

    # Test 3: very large line requiring repeated chunk discards.
    huge = b"x" * (MAX + CHUNK * 3 + 17) + b"\n"
    path.write_bytes(huge + valid)

    with path.open("rb") as handle:
        status, line, discarding = c.read_alert_line(handle)
        assert status == "discarding"
        assert line is None
        assert discarding is True

        discard_calls = 0
        while True:
            status, line, discarding = c.read_alert_line(
                handle, discarding=True
            )
            discard_calls += 1

            if status == "oversized":
                break

            assert status == "discarding"
            assert line is None
            assert discarding is True

        assert discard_calls >= 3

        status, line, discarding = c.read_alert_line(handle)
        assert status == "line"
        assert line == valid
        print(
            "PASS: multi-chunk oversized line discarded; "
            "next valid line preserved"
        )

    # Test 4: oversized incomplete line ending at EOF.
    path.write_bytes(b"x" * (MAX + 1))

    with path.open("rb") as handle:
        status, line, discarding = c.read_alert_line(handle)
        assert status == "discarding"
        assert discarding is True

        status, line, discarding = c.read_alert_line(
            handle, discarding=True
        )
        assert status == "eof"
        assert line is None
        assert discarding is False
        print("PASS: oversized incomplete line reaches EOF safely")

print("PASS: STEP330-24A ALL TESTS")
PY
