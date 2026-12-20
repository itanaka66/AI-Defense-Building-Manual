# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 212 — Chapter 2: Handling Duplicates
# Run on: LXC401
# Script 1 of chapter 2 in this part

unshare --net python3 - <<'PY'
import importlib.util
import subprocess

path = "/usr/local/libexec/firewall-executor-test/firewall_nftables.py"
spec = importlib.util.spec_from_file_location("firewall_nftables", path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

baseline = (
    "add table inet filter\n"
    "add chain inet filter input { type filter hook input priority 0; policy drop; }\n"
    "add rule inet filter input ct state established,related accept\n"
)
subprocess.run([m.NFT, "-f", "-"], input=baseline, text=True, capture_output=True, check=True)
m.run_nft(m.build_install_batch({
    "installed": False,
    "set_present": False,
    "rule_present": False,
    "rule_handle": None,
}))

m.run_nft(m.build_block_batch("8.8.8.8", 30))
first = m.inspect_block_details("8.8.8.8")
duplicate = subprocess.run(
    [m.NFT, "-f", "-"],
    input=m.build_block_batch("8.8.8.8", 60),
    text=True,
    capture_output=True,
)
second = m.inspect_block_details("8.8.8.8")

print("FIRST:", first)
print("DUPLICATE_RETURN_CODE:", duplicate.returncode)
print("DUPLICATE_STDERR:", duplicate.stderr.strip())
print("SECOND:", second)
print("TTL_EXTENDED:", second["expires_ms"] > first["expires_ms"])
print("TEST_NAMESPACE_ONLY: true")
PY
