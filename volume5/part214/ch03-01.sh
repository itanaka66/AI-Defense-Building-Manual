# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 214 — Chapter 3: Fixing the Reading
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
source = path.read_text(encoding="utf-8")

start_marker = "def inspect_block_details(ip):\n"
end_marker = "\ndef inspect_block(ip):"
if source.count(start_marker) != 1 or source.count(end_marker) != 1:
    raise SystemExit("ABORT: function_boundary_mismatch")

start = source.index(start_marker)
end = source.index(end_marker, start)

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
    "    sets = []",
    "    for item in state[\"nftables\"]:",
    "        if not isinstance(item, dict):",
    "            raise FirewallError(\"nft_output_invalid\")",
    "        entry = item.get(\"set\")",
    "        if not isinstance(entry, dict):",
    "            continue",
    "        if entry.get(\"family\") == FAMILY and entry.get(\"table\") == TABLE and entry.get(\"name\") == SET:",
    "            sets.append(entry)",
    "    if len(sets) != 1:",
    "        raise FirewallError(\"nft_output_ambiguous\" if sets else \"dynamic_set_unavailable\")",
    "    elements = sets[0].get(\"elem\", [])",
    "    if not isinstance(elements, list):",
    "        raise FirewallError(\"nft_output_invalid\")",
    "    matches = []",
    "    for item in elements:",
    "        if not isinstance(item, dict) or set(item) != {\"elem\"}:",
    "            raise FirewallError(\"nft_output_invalid\")",
    "        element = item[\"elem\"]",
    "        if not isinstance(element, dict) or not isinstance(element.get(\"val\"), str):",
    "            raise FirewallError(\"nft_output_invalid\")",
    "        if element[\"val\"] == address:",
    "            expires = element.get(\"expires\")",
    "            if type(expires) is not int or expires < 0:",
    "                raise FirewallError(\"nft_expiry_unverifiable\")",
    "            matches.append(expires)",
    "    if len(matches) > 1:",
    "        raise FirewallError(\"nft_output_ambiguous\")",
    "    if not matches:",
    "        return {\"present\": False, \"expires_seconds\": None}",
    "    return {\"present\": True, \"expires_seconds\": matches[0]}",
    "",
]
candidate = source[:start] + "\n".join(lines) + source[end:]

if candidate.count('"expires_ms"') != 1:
    raise SystemExit("ABORT: remaining_reference_count_mismatch")

candidate = candidate.replace('"expires_ms"', '"expires_seconds"')
ast.parse(candidate)
compile(candidate, str(path), "exec")

path.write_text(candidate, encoding="utf-8")
print("SOURCE_UPDATED: true")
print("AST_PARSE: PASS")
print("COMPILE: PASS")
print("EXPIRES_KEY_RENAMED: 3")
PY
