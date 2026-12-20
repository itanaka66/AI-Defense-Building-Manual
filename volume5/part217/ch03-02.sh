# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 217 — Chapter 3: Checking Jump Targets
# Run on: LXC401
# Script 2 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path
import shutil
import ast

p = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
backup = Path(str(p) + ".pre-control-flow-validation-20261219")
source = p.read_text()

anchor = '''    rules = []
    for position, item in enumerate(items):
'''
replacement = '''    table_chains = [
        item["chain"] for item in items
        if isinstance(item, dict)
        and isinstance(item.get("chain"), dict)
        and item["chain"].get("family") == FAMILY
        and item["chain"].get("table") == TABLE
    ]
    if sum(1 for candidate in table_chains if candidate.get("hook") == "input") != 1:
        raise FirewallError("nft_snapshot_input_hook_ambiguous")

    def contains_jump_or_goto(value):
        if isinstance(value, dict):
            if "jump" in value or "goto" in value:
                return True
            return any(contains_jump_or_goto(v) for v in value.values())
        if isinstance(value, list):
            return any(contains_jump_or_goto(v) for v in value)
        return False

    for item in items:
        if not isinstance(item, dict):
            raise FirewallError("nft_snapshot_output_invalid")
        candidate = item.get("rule")
        if not isinstance(candidate, dict):
            continue
        if (
            candidate.get("family") == FAMILY
            and candidate.get("table") == TABLE
        ):
            if not isinstance(candidate.get("chain"), str):
                raise FirewallError("nft_snapshot_rule_invalid")
            if not isinstance(candidate.get("expr"), list):
                raise FirewallError("nft_snapshot_rule_invalid")
            if contains_jump_or_goto(candidate["expr"]):
                raise FirewallError("nft_snapshot_control_flow_unsupported")

    rules = []
    for position, item in enumerate(items):
'''
if source.count(anchor) != 1:
    raise SystemExit("PATCH_ABORTED: source anchor mismatch")

updated = source.replace(anchor, replacement, 1)
ast.parse(updated)
compile(updated, str(p), "exec")
shutil.copy2(p, backup)
p.write_text(updated)

print("PATCH_APPLIED")
print("BACKUP:", backup)
print("AST_PARSE_PASS")
print("PY_COMPILE_PASS")
print("LINES:", len(updated.splitlines()))
PY
