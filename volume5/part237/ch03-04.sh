# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 237 — Chapter 3: The Upper Bound of the Remaining Time
# Run on: LXC401
# Script 4 of chapter 3 in this part

sudo python3 - <<'PY'
from pathlib import Path
import ast

path = Path("/usr/local/libexec/firewall_inspect_snapshot.py")
source = path.read_text()
old = '''        if type(expires) is not int or expires < 0:
            raise FirewallError("nft_snapshot_expiry_invalid")
'''
new = '''        if (
            type(expires) is not int
            or expires < 0
            or expires > element_timeout
        ):
            raise FirewallError("nft_snapshot_expiry_invalid")
'''
count = source.count(old)
if count != 1:
    raise SystemExit(f"ABORT: expected one target, found {count}")
updated = source.replace(old, new, 1)
ast.parse(updated)
compile(updated, str(path), "exec")
path.write_text(updated)
print("SOURCE_PATCH_APPLIED_AST_PARSE_PASS")
PY
