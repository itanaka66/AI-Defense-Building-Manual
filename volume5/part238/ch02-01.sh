# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 238 — Chapter 2: Fixing the Module
# Run on: LXC401
# Script 1 of chapter 2 in this part

sudo python3 - <<'PY'
from pathlib import Path
import ast

path = Path("/usr/local/libexec/firewall_inspect_snapshot.py")
source = path.read_text()

old = '''                    if any(name not in table_set_names for name in referenced_sets):
                        raise FirewallError("nft_snapshot_set_reference_invalid")
'''
new = '''                    if any(name not in table_set_names for name in referenced_sets):
                        raise FirewallError("nft_snapshot_set_reference_invalid")
                    if SET in referenced_sets and (
                        rule_chain != CHAIN
                        or candidate.get("comment") != "ai-defense-dynamic-block"
                    ):
                        raise FirewallError("nft_snapshot_set_reference_ambiguous")
'''

if source.count(old) != 1:
    raise SystemExit("PATCH_ABORT: expected source block count is not 1")

updated = source.replace(old, new, 1)
ast.parse(updated)
compile(updated, str(path), "exec")
path.write_text(updated)
print("SOURCE_PATCH_APPLIED_AST_PARSE_PASS")
PY
