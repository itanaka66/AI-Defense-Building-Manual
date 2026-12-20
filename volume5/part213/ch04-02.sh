# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 213 — Chapter 4: Regression
# Run on: LXC401
# Script 2 of chapter 4 in this part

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
fw.run_nft(fw.build_install_batch(clean))

added = fw.block_ip("9.9.9.9", 60)
assert added["present"] is True
assert 0 <= added["expires_ms"] <= 60000
print("BLOCK_ADD_AND_VERIFY: PASS")

try:
    fw.block_ip("9.9.9.9", 60)
except fw.FirewallError as exc:
    assert str(exc) == "block_already_exists"
    print("DUPLICATE_BLOCK_REJECTED: PASS")
else:
    raise AssertionError("duplicate_block_accepted")

removed = fw.unblock_ip("9.9.9.9")
assert removed["present"] is False
assert removed["expires_ms"] is None
print("UNBLOCK_AND_VERIFY: PASS")

try:
    fw.unblock_ip("9.9.9.9")
except fw.FirewallError as exc:
    assert str(exc) == "block_not_found"
    print("MISSING_BLOCK_REJECTED: PASS")
else:
    raise AssertionError("missing_block_accepted")

print("RESULT: 4/4 PASS")
print("TEST_NAMESPACE_ONLY: true")
PY
