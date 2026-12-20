# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 227 — Chapter 2: Creating a Read-Only Module
# Run on: LXC401
# Script 3 of chapter 2 in this part

python3 - <<'PY'
import ast
from pathlib import Path

source = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
target = Path("/usr/local/libexec/firewall_inspect_snapshot.py")
text = source.read_text()
tree = ast.parse(text)

wanted = {
    "NFT", "FAMILY", "TABLE", "CHAIN", "SET", "MAX_TTL",
    "FirewallError", "validate_target",
    "_read_nft_ruleset_snapshot",
    "_inspect_snapshot_set",
    "_inspect_snapshot_chain",
    "inspect_snapshot",
}
parts = []
for node in tree.body:
    name = None
    if isinstance(node, (ast.FunctionDef, ast.ClassDef)):
        name = node.name
    elif isinstance(node, ast.Assign):
        name = next(
            (item.id for item in node.targets if isinstance(item, ast.Name)),
            None,
        )
    if name in wanted:
        parts.append(ast.get_source_segment(text, node))

missing = wanted - {
    node.name for node in tree.body
    if isinstance(node, (ast.FunctionDef, ast.ClassDef))
} - {
    item.id for node in tree.body if isinstance(node, ast.Assign)
    for item in node.targets if isinstance(item, ast.Name)
}
if missing:
    raise SystemExit(f"missing source definitions: {sorted(missing)}")

header = "import ipaddress\nimport subprocess\n\n"
target.write_text(header + "\n\n".join(parts) + "\n")
target.chmod(0o644)
compile(target.read_text(), str(target), "exec")
print(f"created: {target}")
print(f"bytes: {target.stat().st_size}")
print("syntax: OK")
PY
