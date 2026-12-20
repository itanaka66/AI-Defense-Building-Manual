# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 6: Comprehensive Tests for Sensitive Information and Input Validation
# Section: 6.3 Fixing the Control-Character Filter
# Run on: security-core VM 220 (root)
# Script 8 of chapter 6 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")

for number, line in enumerate(
    path.read_text(encoding="utf-8").splitlines(),
    start=1,
):
    if 125 <= number <= 134:
        print(number, repr(line))
PY
