# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 211 — Chapter 3: Judging the Installation State
# Section: 3.4 Fixing the Newlines
# Run on: LXC401
# Script 7 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path
import ast

path = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
source = path.read_text()
start = source.find("def build_install_batch(installation_state=None):\n")
end = source.find("\ndef build_block_batch(", start)
if start < 0 or end < 0:
    raise SystemExit("ABORT: function boundary mismatch")

batch = (
    "add set inet filter dynamic_block_v4 { type ipv4_addr; "
    "flags timeout; timeout 900s; }\n"
    'insert rule inet filter input ip saddr @dynamic_block_v4 drop comment "ai-defense-dynamic-block"\n'
)
lines = [
    "def build_install_batch(installation_state=None):",
    "    expected = {",
    '        "installed": False,',
    '        "set_present": False,',
    '        "rule_present": False,',
    '        "rule_handle": None,',
    "    }",
    "    if installation_state is None:",
    '        raise FirewallError("installation_state_required")',
    "    if installation_state != expected:",
    '        raise FirewallError("installation_state_not_clean")',
    "    return " + repr(batch),
]
updated = source[:start] + "\n".join(lines) + "\n" + source[end:]
ast.parse(updated)
compile(updated, str(path), "exec")
path.write_text(updated)
print("SOURCE_UPDATED: true")
print("AST_PARSE: PASS")
print("COMPILE: PASS")
print("NFTABLES_INVOKED: false")
PY
