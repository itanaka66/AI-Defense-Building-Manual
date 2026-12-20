# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 219 — Chapter 2: Checking the Shape of Elements
# Run on: LXC401
# Script 2 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
source = p.read_text()
old = '''    matches = []
    for item in elements:
        if not isinstance(item, dict) or set(item) != {"elem"}:
            raise FirewallError("nft_snapshot_element_invalid")
        element = item["elem"]
        if not isinstance(element, dict):
            raise FirewallError("nft_snapshot_element_invalid")
        value = element.get("val")
        if not isinstance(value, str):
            raise FirewallError("nft_snapshot_element_invalid")
        if value == address:
            expires = element.get("expires")
            if type(expires) is not int or expires < 0:
                raise FirewallError("nft_snapshot_expiry_invalid")
            matches.append(expires)
'''
new = '''    matches = []
    for item in elements:
        if not isinstance(item, dict) or set(item) != {"elem"}:
            raise FirewallError("nft_snapshot_element_invalid")
        element = item["elem"]
        if not isinstance(element, dict) or set(element) != {"val", "expires"}:
            raise FirewallError("nft_snapshot_element_invalid")
        value = element["val"]
        if not isinstance(value, str):
            raise FirewallError("nft_snapshot_element_invalid")
        try:
            parsed_value = ipaddress.ip_address(value)
        except ValueError as exc:
            raise FirewallError("nft_snapshot_element_invalid") from exc
        if parsed_value.version != 4 or str(parsed_value) != value:
            raise FirewallError("nft_snapshot_element_invalid")
        expires = element["expires"]
        if type(expires) is not int or expires < 0:
            raise FirewallError("nft_snapshot_expiry_invalid")
        if value == address:
            matches.append(expires)
'''
count = source.count(old)
if count != 1:
    raise SystemExit(f"PATCH_ABORTED: expected one match, found {count}")
p.write_text(source.replace(old, new, 1))
print("ELEMENT_VALIDATION_PATCH_APPLIED")
PY
