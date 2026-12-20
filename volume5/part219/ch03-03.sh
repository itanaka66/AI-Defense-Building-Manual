# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 219 — Chapter 3: Checking Handles and References
# Run on: LXC401
# Script 3 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
s = p.read_text()

old = '''def _inspect_snapshot_set(items, address):
    sets = []
'''
new = '''def _inspect_snapshot_set(items, address):
    table_sets = [
        item["set"] for item in items
        if isinstance(item, dict)
        and isinstance(item.get("set"), dict)
        and item["set"].get("family") == FAMILY
        and item["set"].get("table") == TABLE
    ]
    set_names = []
    set_handles = set()
    for candidate in table_sets:
        name = candidate.get("name")
        handle = candidate.get("handle")
        if (
            not isinstance(name, str) or not name
            or type(handle) is not int or handle <= 0
            or name in set_names or handle in set_handles
        ):
            raise FirewallError("nft_snapshot_set_identity_ambiguous")
        set_names.append(name)
        set_handles.add(handle)

    sets = []
'''
assert s.count(old) == 1
s = s.replace(old, new, 1)

old = '''    table_chains = [
        item["chain"] for item in items
        if isinstance(item, dict)
        and isinstance(item.get("chain"), dict)
        and item["chain"].get("family") == FAMILY
        and item["chain"].get("table") == TABLE
    ]
    if sum(1 for candidate in table_chains if candidate.get("hook") == "input") != 1:
        raise FirewallError("nft_snapshot_input_hook_ambiguous")
'''
new = '''    table_chains = [
        item["chain"] for item in items
        if isinstance(item, dict)
        and isinstance(item.get("chain"), dict)
        and item["chain"].get("family") == FAMILY
        and item["chain"].get("table") == TABLE
    ]
    chain_names = set()
    chain_handles = set()
    for candidate in table_chains:
        name = candidate.get("name")
        handle = candidate.get("handle")
        if (
            not isinstance(name, str) or not name
            or type(handle) is not int or handle <= 0
            or name in chain_names or handle in chain_handles
        ):
            raise FirewallError("nft_snapshot_chain_identity_ambiguous")
        chain_names.add(name)
        chain_handles.add(handle)

    if sum(1 for candidate in table_chains if candidate.get("hook") == "input") != 1:
        raise FirewallError("nft_snapshot_input_hook_ambiguous")

    table_set_names = {
        item["set"]["name"] for item in items
        if isinstance(item, dict)
        and isinstance(item.get("set"), dict)
        and item["set"].get("family") == FAMILY
        and item["set"].get("table") == TABLE
        and isinstance(item["set"].get("name"), str)
    }
    rule_handles_by_chain = {}
'''
assert s.count(old) == 1
s = s.replace(old, new, 1)

old = '''            if not isinstance(candidate.get("chain"), str):
                raise FirewallError("nft_snapshot_rule_invalid")
            if not isinstance(candidate.get("expr"), list):
                raise FirewallError("nft_snapshot_rule_invalid")
            for expression in candidate["expr"]:
'''
new = '''            rule_chain = candidate.get("chain")
            rule_handle = candidate.get("handle")
            if (
                not isinstance(rule_chain, str)
                or rule_chain not in chain_names
                or type(rule_handle) is not int
                or rule_handle <= 0
            ):
                raise FirewallError("nft_snapshot_rule_reference_invalid")
            chain_rule_handles = rule_handles_by_chain.setdefault(rule_chain, set())
            if rule_handle in chain_rule_handles:
                raise FirewallError("nft_snapshot_rule_handle_ambiguous")
            chain_rule_handles.add(rule_handle)

            if not isinstance(candidate.get("expr"), list):
                raise FirewallError("nft_snapshot_rule_invalid")
            for expression in candidate["expr"]:
'''
assert s.count(old) == 1
s = s.replace(old, new, 1)

old = '''                if "match" in expression and not valid_match(expression["match"]):
                    raise FirewallError("nft_snapshot_match_unsupported")
'''
new = '''                if "match" in expression:
                    match = expression["match"]
                    if not valid_match(match):
                        raise FirewallError("nft_snapshot_match_unsupported")
                    right = match.get("right") if isinstance(match, dict) else None
                    referenced_sets = []
                    if isinstance(right, str) and right.lstrip("@") == SET:
                        referenced_sets.append(SET)
                    elif isinstance(right, dict) and set(right) == {"set"}:
                        values = right["set"]
                        if isinstance(values, str) and values.lstrip("@") == SET:
                            referenced_sets.append(SET)
                        elif isinstance(values, list):
                            referenced_sets.extend(
                                value.lstrip("@") for value in values
                                if isinstance(value, str) and value.lstrip("@") == SET
                            )
                    if any(name not in table_set_names for name in referenced_sets):
                        raise FirewallError("nft_snapshot_set_reference_invalid")
'''
assert s.count(old) == 1
s = s.replace(old, new, 1)

p.write_text(s)
print("PATCH_APPLIED")
print("LINES:", len(s.splitlines()))
PY
