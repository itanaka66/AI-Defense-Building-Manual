# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 217 — Chapter 2: Set and Chain Attributes
# Section: 2.1 Adding the Judgment
# Run on: LXC401
# Script 1 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path
import shutil
import ast

p = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
backup = Path(str(p) + ".pre-snapshot-chain-validation-20261219")
source = p.read_text()

old_set = '''    entry = sets[0]
    if (
        entry.get("type") != "ipv4_addr"
'''
new_set = '''    entry = sets[0]
    allowed_set_keys = {
        "family", "table", "name", "type", "handle",
        "flags", "timeout", "elem",
    }
    required_set_keys = allowed_set_keys - {"elem"}
    if (
        not required_set_keys.issubset(entry)
        or not set(entry).issubset(allowed_set_keys)
        or entry.get("family") != FAMILY
        or entry.get("table") != TABLE
        or entry.get("name") != SET
        or entry.get("type") != "ipv4_addr"
'''
old_chain = '''    if len(chains) != 1:
        raise FirewallError("nft_snapshot_chain_ambiguous")

    rules = []
'''
new_chain = '''    if len(chains) != 1:
        raise FirewallError("nft_snapshot_chain_ambiguous")

    chain = chains[0]
    if (
        type(chain.get("handle")) is not int
        or chain["handle"] <= 0
        or chain.get("type") != "filter"
        or chain.get("hook") != "input"
        or type(chain.get("prio")) is not int
        or chain["prio"] != 0
        or chain.get("policy") != "drop"
    ):
        raise FirewallError("nft_snapshot_chain_invalid")

    rules = []
'''
if source.count(old_set) != 1 or source.count(old_chain) != 1:
    raise SystemExit("PATCH_ABORTED: expected source anchors not unique")

shutil.copy2(p, backup)
updated = source.replace(old_set, new_set, 1).replace(old_chain, new_chain, 1)
ast.parse(updated)
compile(updated, str(p), "exec")
p.write_text(updated)
print("PATCH_APPLIED")
print("BACKUP:", backup)
print("AST_PARSE_PASS")
print("PY_COMPILE_PASS")
print("LINES:", len(updated.splitlines()))
PY
