# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 213 — Chapter 2: Boundary Conditions
# Run on: LXC401
# Script 2 of chapter 2 in this part

unshare --net python3 - <<'PY'
import sys
import subprocess

sys.path.insert(0, "/usr/local/libexec/firewall-executor-test")
import firewall_nftables as fw

def nft(batch):
    p = subprocess.run(
        [fw.NFT, "-f", "-"], input=batch,
        text=True, capture_output=True, timeout=5
    )
    if p.returncode:
        raise RuntimeError(p.stderr.strip() or "nft_failed")

def reset():
    subprocess.run(
        [fw.NFT, "delete", "table", "inet", "filter"],
        capture_output=True, text=True, timeout=5
    )
    nft(
        "add table inet filter\n"
        "add chain inet filter input { type filter hook input priority 0; policy drop; }\n"
        "add rule inet filter input ct state established,related accept\n"
    )

def inspect_case(name, set_definition, add_rule=True):
    reset()
    nft("add set inet filter dynamic_block_v4 { " + set_definition + " }\n")
    if add_rule:
        nft(
            'insert rule inet filter input ip saddr @dynamic_block_v4 '
            'drop comment "ai-defense-dynamic-block"\n'
        )
    try:
        result = fw.inspect_installation_state()
        print(name + ": ACCEPTED " + repr(result))
    except Exception as exc:
        print(name + ": REJECTED " + type(exc).__name__ + ": " + str(exc))

inspect_case(
    "VALID_900S",
    "type ipv4_addr; flags timeout; timeout 900s;"
)
inspect_case(
    "WRONG_TIMEOUT_60S",
    "type ipv4_addr; flags timeout; timeout 60s;"
)
inspect_case(
    "MISSING_DEFAULT_TIMEOUT",
    "type ipv4_addr; flags timeout;"
)
inspect_case(
    "WRONG_FLAGS",
    "type ipv4_addr; flags interval;"
)
inspect_case(
    "WRONG_TYPE",
    "type ipv6_addr; flags timeout; timeout 900s;",
    add_rule=False
)

print("TEST_NAMESPACE_ONLY: true")
PY
