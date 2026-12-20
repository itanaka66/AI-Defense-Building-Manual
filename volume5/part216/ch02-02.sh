# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 2: Adding the Functions
# Section: 2.2 Reading the Ruleset Once
# Run on: LXC401
# Script 2 of chapter 2 in this part

cat >> /usr/local/libexec/firewall-executor-test/firewall_nftables.py <<'PY'


def _read_nft_ruleset_snapshot():
    import hashlib
    import json
    import uuid
    from datetime import datetime, timezone

    try:
        result = subprocess.run(
            [NFT, "-j", "list", "ruleset"],
            capture_output=True,
            text=True,
            timeout=5,
            check=False,
        )
    except Exception as exc:
        raise FirewallError("nft_snapshot_execution_failed") from exc

    if result.returncode != 0:
        raise FirewallError("nft_snapshot_command_rejected")

    raw = result.stdout
    try:
        state = json.loads(raw)
    except Exception as exc:
        raise FirewallError("nft_snapshot_output_invalid") from exc

    if not isinstance(state, dict) or not isinstance(state.get("nftables"), list):
        raise FirewallError("nft_snapshot_output_invalid")

    return {
        "items": state["nftables"],
        "snapshot_id": str(uuid.uuid4()),
        "captured_at": datetime.now(timezone.utc).isoformat(),
        "raw_sha256": hashlib.sha256(raw.encode("utf-8")).hexdigest(),
    }
PY
