# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 217 — Chapter 2: Set and Chain Attributes
# Section: 2.2 Another Set with the Same Name
# Run on: LXC401
# Script 5 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path
import shutil
import ast

p = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
backup = Path(str(p) + ".pre-set-identity-fix-20261219")
source = p.read_text()

old = '''            if (
                entry.get("family") == FAMILY
                and entry.get("table") == TABLE
                and entry.get("name") == SET
            ):
                sets.append(entry)
'''
new = '''            if entry.get("name") == SET:
                sets.append(entry)
'''
if source.count(old) != 1:
    raise SystemExit("PATCH_ABORTED: source anchor mismatch")

updated = source.replace(old, new, 1)
ast.parse(updated)
compile(updated, str(p), "exec")
shutil.copy2(p, backup)
p.write_text(updated)

print("PATCH_APPLIED")
print("BACKUP:", backup)
print("AST_PARSE_PASS")
print("PY_COMPILE_PASS")
PY
