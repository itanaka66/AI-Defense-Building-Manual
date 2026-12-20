# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 213 — Chapter 3: Validating the Set Definition
# Run on: LXC401
# Script 3 of chapter 3 in this part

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

def check(name, definition, expected, add_rule=True):
    reset()
    nft("add set inet filter dynamic_block_v4 { " + definition + " }\n")
    if add_rule:
        nft(
            'insert rule inet filter input ip saddr @dynamic_block_v4 '
            'drop comment "ai-defense-dynamic-block"\n'
        )
    try:
        state = fw.inspect_installation_state()
    except fw.FirewallError as exc:
        actual = str(exc)
        if actual != expected:
            raise AssertionError(name + ": expected " + expected + ", got " + actual)
        print(name + ": PASS (" + actual + ")")
    else:
        if expected != "ACCEPT":
            raise AssertionError(name + ": unexpectedly accepted " + repr(state))
        if state["installed"] is not True:
            raise AssertionError(name + ": invalid installed state")
        print(name + ": PASS (accepted)")

check("VALID_900S", "type ipv4_addr; flags timeout; timeout 900s;", "ACCEPT")
check("WRONG_TIMEOUT_60S", "type ipv4_addr; flags timeout; timeout 60s;", "nft_dynamic_set_invalid")
check("MISSING_TIMEOUT", "type ipv4_addr; flags timeout;", "nft_dynamic_set_invalid")
check("WRONG_FLAGS", "type ipv4_addr; flags interval;", "nft_dynamic_set_invalid")
check("WRONG_TYPE", "type ipv6_addr; flags timeout; timeout 900s;", "nft_dynamic_set_invalid", False)

print("RESULT: 5/5 PASS")
print("TEST_NAMESPACE_ONLY: true")
PY
