# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 237 — Chapter 2: Fixing the Module
# Run on: LXC401
# Script 1 of chapter 2 in this part

sudo python3 - <<'PY'
from pathlib import Path
p = Path("/usr/local/libexec/firewall_inspect_snapshot.py")
s = p.read_text()
old = '''        if not isinstance(element, dict) or set(element) != {"val", "expires"}:
            raise FirewallError("nft_snapshot_element_invalid")
'''
new = '''        if (
            not isinstance(element, dict)
            or set(element) != {"val", "timeout", "expires"}
        ):
            raise FirewallError("nft_snapshot_element_invalid")
        element_timeout = element["timeout"]
        if type(element_timeout) is not int or not 1 <= element_timeout <= MAX_TTL:
            raise FirewallError("nft_snapshot_element_invalid")
'''
assert s.count(old) == 1, f"expected one target, found {s.count(old)}"
updated = s.replace(old, new)
compile(updated, str(p), "exec")
p.write_text(updated)
print("SOURCE_PATCH_APPLIED")
PY
