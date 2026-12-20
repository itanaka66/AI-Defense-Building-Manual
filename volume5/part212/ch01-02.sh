# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 212 — Chapter 1: Automatic Removal at Expiry
# Run on: LXC401
# Script 2 of chapter 1 in this part

unshare --net python3 - <<'PY'
import importlib.util
import subprocess
import time

path = "/usr/local/libexec/firewall-executor-test/firewall_nftables.py"
spec = importlib.util.spec_from_file_location("firewall_nftables", path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

baseline = (
    "add table inet filter\n"
    "add chain inet filter input { type filter hook input priority 0; policy drop; }\n"
    "add rule inet filter input ct state established,related accept\n"
)
subprocess.run(
    [m.NFT, "-f", "-"], input=baseline,
    text=True, capture_output=True, check=True,
)
m.run_nft(m.build_install_batch({
    "installed": False,
    "set_present": False,
    "rule_present": False,
    "rule_handle": None,
}))

m.run_nft(m.build_block_batch("9.9.9.9", 1))
before = m.inspect_block_details("9.9.9.9")
print("BEFORE_EXPIRY_INSPECTION:", before)
assert before["present"] is True
assert type(before["expires_ms"]) is int and before["expires_ms"] >= 0
print("ZERO_EXPIRY_ACCEPTED: PASS")

time.sleep(2)
after = m.inspect_block_details("9.9.9.9")
print("AFTER_EXPIRY_INSPECTION:", after)
assert after == {"present": False, "expires_ms": None}
print("TTL_AUTOMATIC_EXPIRY: PASS")
print("TEST_NAMESPACE_ONLY: true")
PY
