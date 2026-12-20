# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 239 — Chapter 2: Fixing the Executor
# Run on: LXC401
# Script 2 of chapter 2 in this part

sudo /usr/bin/python3 - <<'PY'
from pathlib import Path
import ast

p = Path("/usr/local/libexec/firewall-executor")
source = p.read_text()

anchor = '''            snapshot = inspect_snapshot(record["ip"])
            firewall_state = "set_present" if snapshot["set_present"] else "set_absent"
'''
replacement = '''            snapshot = inspect_snapshot(record["ip"])
            remaining = snapshot.get("remaining_seconds")
            membership = snapshot.get("membership")
            if (
                type(membership) is not bool
                or (
                    remaining is not None
                    and (type(remaining) is not int or remaining < 0)
                )
                or membership is not (
                    remaining is not None and remaining > 0
                )
            ):
                output({
                    "ok": False,
                    "action": "inspect",
                    "error": "nft_snapshot_membership_inconsistent",
                    "mutated": False,
                }, 4)
            firewall_state = "set_present" if snapshot["set_present"] else "set_absent"
'''
if source.count(anchor) != 1:
    raise SystemExit("SOURCE_ANCHOR_COUNT_INVALID")

updated = source.replace(anchor, replacement)
ast.parse(updated)
compile(updated, str(p), "exec")
p.write_text(updated)
print("MEMBERSHIP_CONSISTENCY_PATCH_APPLIED_AST_PARSE_COMPILE_PASS")
PY
