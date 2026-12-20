# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 212 — Chapter 3: Blocking with a Lock
# Run on: LXC401
# Script 2 of chapter 3 in this part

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

first = m.block_ip("8.8.8.8", 60)
print("FIRST_BLOCK:", first)
assert first["present"] is True
assert 0 <= first["expires_ms"] <= 60000
print("BLOCK_IP_SUCCESS: PASS")

try:
    m.block_ip("8.8.8.8", 120)
except m.FirewallError as exc:
    assert str(exc) == "block_already_exists"
    print("DUPLICATE_BLOCK_REJECTED: PASS")
else:
    raise AssertionError("duplicate_block_was_accepted")

second = m.inspect_block_details("8.8.8.8")
print("AFTER_DUPLICATE:", second)
assert second["present"] is True
assert second["expires_ms"] <= first["expires_ms"]
print("DUPLICATE_TTL_NOT_EXTENDED: PASS")

print("TEST_NAMESPACE_ONLY: true")
PY
