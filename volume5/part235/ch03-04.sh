# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 235 — Chapter 3: Sets with the Same Name in Other Tables
# Run on: LXC401
# Script 4 of chapter 3 in this part

sudo python3 - <<'PY'
from pathlib import Path

path = Path("/usr/local/libexec/firewall_inspect_snapshot.py")
source = path.read_text()

old = '''        entry = item.get("set")
        if isinstance(entry, dict):
            if entry.get("name") == SET:
                sets.append(entry)
'''
new = '''        entry = item.get("set")
        if isinstance(entry, dict):
            if (
                entry.get("family") == FAMILY
                and entry.get("table") == TABLE
                and entry.get("name") == SET
            ):
                sets.append(entry)
'''
if source.count(old) != 1:
    raise SystemExit("PATCH_ABORTED: set collection block mismatch")

path.write_text(source.replace(old, new, 1))
print("SET_SCOPE_VALIDATION_PATCHED")
PY
