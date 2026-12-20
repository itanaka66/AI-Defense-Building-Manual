# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 7: Making the State File and inode Handling Strict
# Section: 7.2 Validating the Values in the State File
# Run on: security-core VM 220 (root)
# Script 5 of chapter 7 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

old = '''        inode = int(state["inode"])
        offset = int(state["offset"])

        if inode <= 0 or offset < 0:
            raise ValueError("invalid state")
'''

new = '''        if not isinstance(state, dict):
            raise ValueError("invalid state")

        inode = safe_integer(
            state.get("inode"),
            1,
            9223372036854775807,
        )
        offset = safe_integer(
            state.get("offset"),
            0,
            9223372036854775807,
        )

        if inode is None or offset is None:
            raise ValueError("invalid state")
'''

count = source.count(old)
if count != 1:
    raise SystemExit(
        f"ERROR: Expected exactly one target block, found {count}"
    )

path.write_text(source.replace(old, new), encoding="utf-8")
print("LOAD_STATE VALIDATION PATCH: PASS")
PY
