# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 1: Improving Shutdown Handling
# Section: 1.1 The Problem
# Run on: security-core VM 220 (root)
# Script 4 of chapter 1 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

old = """    finally:
        handle.close()

        if connection is not None:
            connection.close()
"""

print("TARGET_COUNT:", source.count(old))
PY
