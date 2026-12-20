# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 2: Adding the Functions
# Section: 2.3 Reading the Set and Element
# Run on: LXC401
# Script 3 of chapter 2 in this part

cat >> /usr/local/libexec/firewall-executor-test/firewall_nftables.py <<'PY'


def _inspect_snapshot_set(items, address):
    sets = []
    for item in items:
        if not isinstance(item, dict):
            raise FirewallError("nft_snapshot_output_invalid")
        entry = item.get("set")
        if isinstance(entry, dict):
            if (
                entry.get("family") == FAMILY
                and entry.get("table") == TABLE
                and entry.get("name") == SET
            ):
                sets.append(entry)

    if len(sets) > 1:
        raise FirewallError("nft_snapshot_set_ambiguous")

    if not sets:
        return {
            "set_present": False,
            "set_attributes": None,
            "membership": False,
            "remaining_seconds": None,
        }

    entry = sets[0]
    if (
        entry.get("type") != "ipv4_addr"
        or entry.get("flags") != ["timeout"]
        or type(entry.get("timeout")) is not int
        or entry.get("timeout") != MAX_TTL
        or type(entry.get("handle")) is not int
        or entry["handle"] <= 0
    ):
        raise FirewallError("nft_snapshot_set_invalid")

    elements = entry.get("elem", [])
    if not isinstance(elements, list):
        raise FirewallError("nft_snapshot_elements_invalid")

    matches = []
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

    if len(matches) > 1:
        raise FirewallError("nft_snapshot_element_ambiguous")

    return {
        "set_present": True,
        "set_attributes": {
            "type": entry["type"],
            "flags": entry["flags"],
            "timeout": entry["timeout"],
            "handle": entry["handle"],
        },
        "membership": bool(matches),
        "remaining_seconds": matches[0] if matches else None,
    }
PY
