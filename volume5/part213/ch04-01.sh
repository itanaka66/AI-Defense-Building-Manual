# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 213 — Chapter 4: Regression
# Run on: LXC401
# Script 1 of chapter 4 in this part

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

fw.run_nft(fw.build_install_batch(clean))
state = fw.inspect_installation_state()

assert state["installed"] is True
assert state["set_present"] is True
assert state["rule_present"] is True
assert type(state["rule_handle"]) is int and state["rule_handle"] > 0

print("CLEAN_STATE: PASS")
print("INSTALLATION_STATE: PASS")
print("RULE_HANDLE:", state["rule_handle"])
print("TEST_NAMESPACE_ONLY: true")
PY
