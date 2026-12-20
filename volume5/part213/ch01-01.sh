# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 213 — Chapter 1: Basic States
# Run on: LXC401
# Script 1 of chapter 1 in this part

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
    if p.returncode != 0:
        raise RuntimeError(p.stderr.strip() or "nft_failed")

def expect_error(expected):
    try:
        fw.inspect_installation_state()
    except fw.FirewallError as exc:
        if str(exc) != expected:
            raise AssertionError(f"expected={expected}, actual={exc}")
        print(f"{expected}: PASS")
        return
    raise AssertionError(f"expected {expected}, but inspection passed")

nft(
    "add table inet filter\n"
    "add chain inet filter input { type filter hook input priority 0; policy drop; }\n"
    "add rule inet filter input ct state established,related accept\n"
)

clean = fw.inspect_installation_state()
assert clean == {
    "installed": False,
    "set_present": False,
    "rule_present": False,
    "rule_handle": None,
}
print("CLEAN_STATE: PASS")

nft(
    "add set inet filter dynamic_block_v4 "
    "{ type ipv4_addr; flags timeout; timeout 900s; }\n"
)
expect_error("nft_installation_incomplete")

nft("delete set inet filter dynamic_block_v4\n")

fw.run_nft(fw.build_install_batch(clean))
installed = fw.inspect_installation_state()

assert installed["installed"] is True
assert installed["set_present"] is True
assert installed["rule_present"] is True
assert type(installed["rule_handle"]) is int
assert installed["rule_handle"] > 0

print("INSTALLED_STATE: PASS")
print("RULE_HANDLE:", installed["rule_handle"])
print("TEST_NAMESPACE_ONLY: true")
PY
