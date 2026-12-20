# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 211 — Chapter 3: Judging the Installation State
# Section: 3.2 Adding the Judgment Function
# Run on: LXC401
# Script 3 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path
import ast

path = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
source = path.read_text()
if "def inspect_installation_state():" in source:
    raise SystemExit("ABORT: function already exists")

addition = '''

def _read_nft_json(args, error_code):
    import json
    try:
        result = subprocess.run(
            [NFT, "-j", *args],
            capture_output=True,
            text=True,
            timeout=5,
            check=False,
        )
    except Exception as exc:
        raise FirewallError("nft_inspection_failed") from exc
    if result.returncode != 0:
        raise FirewallError(error_code)
    try:
        state = json.loads(result.stdout)
    except Exception as exc:
        raise FirewallError("nft_output_invalid") from exc
    if not isinstance(state, dict) or not isinstance(state.get("nftables"), list):
        raise FirewallError("nft_output_invalid")
    return state["nftables"]


def inspect_installation_state():
    set_items = _read_nft_json(
        ["list", "sets", FAMILY, TABLE],
        "nft_set_inspection_failed",
    )
    chain_items = _read_nft_json(
        ["list", "chain", FAMILY, TABLE, CHAIN],
        "nft_chain_inspection_failed",
    )

    sets = []
    for item in set_items:
        if not isinstance(item, dict):
            raise FirewallError("nft_output_invalid")
        entry = item.get("set")
        if isinstance(entry, dict):
            if entry.get("family") == FAMILY and entry.get("table") == TABLE:
                if entry.get("name") == SET:
                    sets.append(entry)

    rules = []
    for item in chain_items:
        if not isinstance(item, dict):
            raise FirewallError("nft_output_invalid")
        entry = item.get("rule")
        if isinstance(entry, dict):
            if (
                entry.get("family") == FAMILY
                and entry.get("table") == TABLE
                and entry.get("chain") == CHAIN
            ):
                expressions = entry.get("expr")
                if not isinstance(expressions, list):
                    raise FirewallError("nft_output_invalid")
                comment = entry.get("comment")
                if comment == "ai-defense-dynamic-block":
                    rules.append(entry)

    if len(sets) > 1 or len(rules) > 1:
        raise FirewallError("nft_installation_ambiguous")

    set_present = len(sets) == 1
    rule_present = len(rules) == 1

    if set_present != rule_present:
        raise FirewallError("nft_installation_incomplete")

    return {
        "installed": set_present and rule_present,
        "set_present": set_present,
        "rule_present": rule_present,
        "rule_handle": rules[0].get("handle") if rule_present else None,
    }
'''
new_source = source.rstrip() + addition + "\n"
ast.parse(new_source)
compile(new_source, str(path), "exec")
path.write_text(new_source)
print("SOURCE_UPDATED: true")
print("AST_PARSE: PASS")
print("COMPILE: PASS")
print("NFTABLES_INVOKED: false")
PY
