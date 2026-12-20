# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 213 — Chapter 2: Boundary Conditions
# Run on: LXC401
# Script 1 of chapter 2 in this part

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
    p = subprocess.run(
        [fw.NFT, "delete", "table", "inet", "filter"],
        text=True, capture_output=True, timeout=5
    )
    if p.returncode and "No such file" not in p.stderr:
        raise RuntimeError(p.stderr.strip())
    nft(
        "add table inet filter\n"
        "add chain inet filter input { type filter hook input priority 0; policy drop; }\n"
        "add rule inet filter input ct state established,related accept\n"
        "add set inet filter dynamic_block_v4 "
        "{ type ipv4_addr; flags timeout; timeout 900s; }\n"
    )

def check(name, setup):
    reset()
    setup()
    try:
        state = fw.inspect_installation_state()
    except Exception as exc:
        print(name + ": REJECTED (" + type(exc).__name__ + ": " + str(exc) + ")")
    else:
        print(name + ": ACCEPTED (installed=" + str(state["installed"]) + ")")

def late_rule():
    nft(
        'add rule inet filter input ip saddr @dynamic_block_v4 '
        'drop comment "ai-defense-dynamic-block"\n'
    )

def altered_expression():
    nft(
        'insert rule inet filter input tcp dport 22 drop '
        'comment "ai-defense-dynamic-block"\n'
    )

def duplicate_comment():
    nft(
        'insert rule inet filter input ip saddr @dynamic_block_v4 '
        'drop comment "ai-defense-dynamic-block"\n'
        'insert rule inet filter input ip saddr @dynamic_block_v4 '
        'drop comment "ai-defense-dynamic-block"\n'
    )

def bad_set_timeout():
    nft(
        "delete set inet filter dynamic_block_v4\n"
        "add set inet filter dynamic_block_v4 "
        "{ type ipv4_addr; flags timeout; timeout 60s; }\n"
        'insert rule inet filter input ip saddr @dynamic_block_v4 '
        'drop comment "ai-defense-dynamic-block"\n'
    )

check("LATE_DROP_RULE", late_rule)
check("ALTERED_DROP_EXPRESSION", altered_expression)
check("DUPLICATE_RULE_COMMENT", duplicate_comment)
check("INVALID_SET_TIMEOUT", bad_set_timeout)

print("TEST_NAMESPACE_ONLY: true")
PY
