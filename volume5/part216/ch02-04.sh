# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 2: Adding the Functions
# Section: 2.4 Reading the Rule Positions
# Run on: LXC401
# Script 4 of chapter 2 in this part

cat >> /usr/local/libexec/firewall-executor-test/firewall_nftables.py <<'PY'


def _inspect_snapshot_chain(items):
    chains = []
    for item in items:
        if not isinstance(item, dict):
            raise FirewallError("nft_snapshot_output_invalid")
        entry = item.get("chain")
        if isinstance(entry, dict):
            if (
                entry.get("family") == FAMILY
                and entry.get("table") == TABLE
                and entry.get("name") == CHAIN
            ):
                chains.append(entry)

    if len(chains) != 1:
        raise FirewallError("nft_snapshot_chain_ambiguous")

    rules = []
    for position, item in enumerate(items):
        entry = item.get("rule") if isinstance(item, dict) else None
        if not isinstance(entry, dict):
            continue
        if (
            entry.get("family") == FAMILY
            and entry.get("table") == TABLE
            and entry.get("chain") == CHAIN
        ):
            rules.append((position, entry))

    def established_accept(expr):
        return (
            isinstance(expr, list)
            and len(expr) == 2
            and isinstance(expr[0], dict)
            and set(expr[0]) == {"match"}
            and isinstance(expr[0]["match"], dict)
            and expr[0]["match"].get("op") == "in"
            and expr[0]["match"].get("left") == {"ct": {"key": "state"}}
            and expr[0]["match"].get("right") == ["established", "related"]
            and expr[1] == {"accept": None}
        )

    def dynamic_drop(expr):
        if not isinstance(expr, list) or len(expr) != 2:
            return False
        first = expr[0]
        if not isinstance(first, dict) or set(first) != {"match"}:
            return False
        match = first["match"]
        if not isinstance(match, dict):
            return False
        if (
            set(match) != {"op", "left", "right"}
            or match.get("op") not in ("in", "==")
            or match.get("left") != {
                "payload": {"protocol": "ip", "field": "saddr"}
            }
        ):
            return False
        right = match.get("right")
        valid = (
            isinstance(right, str) and right in ("@" + SET, SET)
        ) or (
            isinstance(right, dict)
            and set(right) == {"set"}
            and (
                right["set"] in ("@" + SET, SET)
                if isinstance(right["set"], str)
                else right["set"] in (["@" + SET], [SET])
                if isinstance(right["set"], list)
                else False
            )
        )
        return valid and expr[1] == {"drop": None}

    established = [
        position for position, rule in rules
        if established_accept(rule.get("expr"))
    ]
    tagged = [
        (position, rule) for position, rule in rules
        if rule.get("comment") == "ai-defense-dynamic-block"
    ]

    if len(established) != 1 or len(tagged) > 1:
        raise FirewallError("nft_snapshot_rule_ambiguous")

    if not tagged:
        return {
            "rule_present": False,
            "rule_handle": None,
            "rule_position": None,
            "established_position": established[0],
        }

    position, rule = tagged[0]
    handle = rule.get("handle")
    if type(handle) is not int or handle <= 0:
        raise FirewallError("nft_snapshot_rule_handle_invalid")
    if not dynamic_drop(rule.get("expr")):
        raise FirewallError("nft_snapshot_dynamic_rule_invalid")
    if position >= established[0]:
        raise FirewallError("nft_snapshot_rule_order_invalid")

    return {
        "rule_present": True,
        "rule_handle": handle,
        "rule_position": position,
        "established_position": established[0],
    }
PY
