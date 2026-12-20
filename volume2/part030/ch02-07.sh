# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 30 — Chapter 2: Fixing the Search
# Section: 2.3 The Fix
# Run on: VM 220
# Script 7 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/usr/local/lib/wazuh-collector/collector.py")
source = path.read_text()

old = '''                if entry.is_dir(follow_symlinks=False):
                    pending.append(Path(entry.path))
                    continue
'''

new = '''                if entry.is_dir(follow_symlinks=False):
                    if entry.name.startswith("."):
                        continue
                    pending.append(Path(entry.path))
                    continue
'''

count = source.count(old)
if count != 1:
    raise SystemExit(f"Safety check failed: {count} matches for the target code. No changes made")

path.write_text(source.replace(old, new, 1))
print("Fix complete: hidden directories excluded from the search")
PY
