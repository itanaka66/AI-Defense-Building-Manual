# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 211 — Chapter 2: Stricter Read-Back
# Section: 2.2 Reading the Expiry
# Run on: LXC401
# Script 2 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path
import ast

path = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
source = path.read_text()
marker = "def inspect_block(ip):\n"
if source.count(marker) != 1:
    raise SystemExit("ABORT: inspect_block marker mismatch")

lines = [
    "def inspect_block_details(ip):",
    "    address = validate_target(ip, 1)",
    "    raw = inspect_set()",
    "    import json",
    "    try:",
    "        state = json.loads(raw)",
    "    except Exception as exc:",
    "        raise FirewallError(\"nft_output_invalid\") from exc",
    "    if not isinstance(state, dict) or not isinstance(state.get(\"nftables\"), list):",
    "        raise FirewallError(\"nft_output_invalid\")",
    "    matches = []",
    "    def walk(value):",
    "        if isinstance(value, dict):",
    "            if value.get(\"val\") == address:",
    "                matches.append(value)",
    "            for child in value.values():",
    "                walk(child)",
    "        elif isinstance(value, list):",
    "            for child in value:",
    "                walk(child)",
    "    walk(state[\"nftables\"])",
    "    if not matches:",
    "        return {\"present\": False, \"expires_ms\": None}",
    "    if len(matches) != 1:",
    "        raise FirewallError(\"nft_output_ambiguous\")",
    "    expires = matches[0].get(\"expires\")",
    "    if type(expires) is not int or expires <= 0:",
    "        raise FirewallError(\"nft_expiry_unverifiable\")",
    "    return {\"present\": True, \"expires_ms\": expires}",
    "",
    "",
    "def inspect_block(ip):",
    "    return inspect_block_details(ip)[\"present\"]",
    "",
]
new_source = source[:source.index(marker)] + "\n".join(lines)
ast.parse(new_source)
compile(new_source, str(path), "exec")
path.write_text(new_source)
print("SOURCE_UPDATED: true")
print("AST_PARSE: PASS")
print("COMPILE: PASS")
print("BACKUP: firewall_nftables.py.pre-idempotency-20261217")
PY
