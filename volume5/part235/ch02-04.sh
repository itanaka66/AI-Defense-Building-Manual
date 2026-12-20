# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 235 — Chapter 2: Blocking Rules in Other Chains
# Run on: LXC401
# Script 4 of chapter 2 in this part

sudo python3 - <<'PY'
from pathlib import Path

path = Path("/usr/local/libexec/firewall_inspect_snapshot.py")
source = path.read_text()

old = '''    rule_handles_by_chain = {}

    def contains_jump_or_goto(value):
'''
new = '''    rule_handles_by_chain = {}
    all_tagged_rules = []

    def contains_jump_or_goto(value):
'''
if source.count(old) != 1:
    raise SystemExit("PATCH_ABORTED: collection insertion point mismatch")
source = source.replace(old, new, 1)

old = '''            rule_chain = candidate.get("chain")
            rule_handle = candidate.get("handle")
'''
new = '''            if candidate.get("comment") == "ai-defense-dynamic-block":
                all_tagged_rules.append(candidate)

            rule_chain = candidate.get("chain")
            rule_handle = candidate.get("handle")
'''
if source.count(old) != 1:
    raise SystemExit("PATCH_ABORTED: rule collection point mismatch")
source = source.replace(old, new, 1)

old = '''    tagged = [
        (position, rule) for position, rule in rules
        if rule.get("comment") == "ai-defense-dynamic-block"
    ]

    if len(established) != 1 or len(tagged) > 1:
        raise FirewallError("nft_snapshot_rule_ambiguous")
'''
new = '''    if len(all_tagged_rules) > 1:
        raise FirewallError("nft_snapshot_dynamic_rule_ambiguous")
    if all_tagged_rules and all_tagged_rules[0].get("chain") != CHAIN:
        raise FirewallError("nft_snapshot_dynamic_rule_ambiguous")

    tagged = [
        (position, rule) for position, rule in rules
        if rule.get("comment") == "ai-defense-dynamic-block"
    ]

    if len(established) != 1 or len(tagged) > 1:
        raise FirewallError("nft_snapshot_rule_ambiguous")
'''
if source.count(old) != 1:
    raise SystemExit("PATCH_ABORTED: tagged validation block mismatch")
source = source.replace(old, new, 1)

path.write_text(source)
print("CROSS_CHAIN_TAG_VALIDATION_PATCHED")
PY
