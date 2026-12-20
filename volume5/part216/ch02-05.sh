# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 2: Adding the Functions
# Section: 2.5 Judging Together
# Run on: LXC401
# Script 5 of chapter 2 in this part

cat >> /usr/local/libexec/firewall-executor-test/firewall_nftables.py <<'PY'


def inspect_snapshot(ip):
    address = validate_target(ip, 1)
    snapshot = _read_nft_ruleset_snapshot()
    set_state = _inspect_snapshot_set(snapshot["items"], address)
    chain_state = _inspect_snapshot_chain(snapshot["items"])

    if set_state["set_present"] != chain_state["rule_present"]:
        raise FirewallError("nft_snapshot_installation_incomplete")

    return {
        "snapshot_id": snapshot["snapshot_id"],
        "captured_at": snapshot["captured_at"],
        "raw_sha256": snapshot["raw_sha256"],
        "target_ip": address,
        "installed": (
            set_state["set_present"] and chain_state["rule_present"]
        ),
        "set_present": set_state["set_present"],
        "set_attributes": set_state["set_attributes"],
        "rule_present": chain_state["rule_present"],
        "rule_handle": chain_state["rule_handle"],
        "rule_ruleset_array_position": chain_state["rule_position"],
        "established_ruleset_array_position": chain_state["established_position"],
        "membership": set_state["membership"],
        "remaining_seconds": set_state["remaining_seconds"],
        "effective_blocked": None,
        "mutated": False,
    }
PY
