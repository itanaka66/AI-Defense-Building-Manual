# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 218 — Chapter 2: An Allowlist of Expression Kinds
# Run on: LXC401
# Script 2 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
source = p.read_text()
old = '''            if not isinstance(candidate.get("expr"), list):
                raise FirewallError("nft_snapshot_rule_invalid")
            if contains_jump_or_goto(candidate["expr"]):
                raise FirewallError("nft_snapshot_control_flow_unsupported")
'''
new = '''            if not isinstance(candidate.get("expr"), list):
                raise FirewallError("nft_snapshot_rule_invalid")
            for expression in candidate["expr"]:
                if (
                    not isinstance(expression, dict)
                    or len(expression) != 1
                    or next(iter(expression)) not in {"match", "accept", "drop"}
                ):
                    raise FirewallError("nft_snapshot_expression_unsupported")
            if contains_jump_or_goto(candidate["expr"]):
                raise FirewallError("nft_snapshot_control_flow_unsupported")
'''
count = source.count(old)
if count != 1:
    raise SystemExit(f"PATCH_ABORTED: expected one target, found {count}")
p.write_text(source.replace(old, new, 1))
print("EXPRESSION_ALLOWLIST_SOURCE_PATCHED")
PY
