# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 8: Overall Verification of the Test Version
# Section: 8.3 Boundary-Value Tests for Line Size
# Run on: security-core VM 220 (root)
# Script 6 of chapter 8 in this part

python3 - <<'PY'
import importlib.util
import tempfile
from pathlib import Path

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

limit = module.MAX_ALERT_LINE_BYTES

cases = [
    ("exact_limit", b"A" * (limit - 1) + b"\n", "line"),
    ("over_limit", b"A" * limit + b"\n", "oversized"),
    ("incomplete", b"A" * (limit - 1), "incomplete"),
    ("huge_line", b"A" * (limit + 200000) + b"\n", "discarding"),
]

for name, content, expected in cases:
    with tempfile.TemporaryFile() as handle:
        handle.write(content)
        handle.seek(0)

        status, line, discarding = module.read_alert_line(handle)

        assert status == expected, (
            name, status, expected
        )

        if name == "exact_limit":
            assert len(line) == limit
        else:
            assert line is None

        if name == "huge_line":
            assert discarding is True

        print(f"{name}: PASS ({status})")

print("LINE SIZE BOUNDARY TESTS: PASS")
PY
