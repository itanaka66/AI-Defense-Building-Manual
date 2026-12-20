# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 32 — Chapter 2: Partial Lines at Switching
# Section: 2.2 Are There Partial Lines in the Archives?
# Run on: VM 220
# Script 3 of chapter 2 in this part

python3 - <<'PY'
import gzip
import json
from pathlib import Path

base = Path("/var/ossec/logs/alerts/2026/Nov")

for path in sorted(base.glob("ossec-alerts-*.json.gz")):
    lines = 0
    invalid = 0
    unterminated = False

    with gzip.open(path, "rb") as f:
        for line in f:
            lines += 1
            if not line.endswith(b"\n"):
                unterminated = True
            try:
                json.loads(line)
            except (json.JSONDecodeError, UnicodeDecodeError):
                invalid += 1

    print(
        f"{path.name}: lines={lines}, "
        f"invalid_json={invalid}, "
        f"unterminated_last_line={unterminated}"
    )
PY
