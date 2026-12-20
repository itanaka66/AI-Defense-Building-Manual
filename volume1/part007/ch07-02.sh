# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 7: DB Failures and the Read Position
# Section: 7.3 Rewinding to the Start of the Line
# Run on: security-core VM 220 (root)
# Script 2 of chapter 7 in this part

python3 - <<'PY'
import tempfile
from pathlib import Path

first = b'{"id":"first"}\n'
second = b'{"id":"second"}\n'

with tempfile.TemporaryDirectory(prefix="step330-26c-") as tmp:
    path = Path(tmp) / "alerts.json"
    path.write_bytes(first + second)

    with path.open("rb") as handle:
        line_start = handle.tell()
        line = handle.readline()

        assert line == first

        # Simulate the run() exception path.
        handle.seek(line_start)
        assert handle.tell() == 0

        # Retry must read the exact same event.
        retry = handle.readline()
        assert retry == first

        # After successful processing, the next event is readable.
        next_line = handle.readline()
        assert next_line == second

        print("PASS: failed event rewound to line_start")
        print("PASS: retry reads identical event")
        print("PASS: subsequent event remains readable")

print("PASS: STEP330-26C ALL TESTS")
PY
