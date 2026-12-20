# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 214 — Chapter 4: Checking in an Isolated Environment
# Run on: LXC401
# Script 1 of chapter 4 in this part

unshare --net python3 - <<'PY'
import sys
import json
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

real_inspect = fw.inspect_set
try:
    fw.inspect_set = lambda: json.dumps({
        "nftables": [
            {"other": {"val": "9.9.9.9", "expires": 30}},
            {"set": {
                "family": "inet", "table": "filter",
                "name": "dynamic_block_v4",
                "elem": []
            }}
        ]
    })
    result = fw.inspect_block_details("9.9.9.9")
    assert result == {"present": False, "expires_seconds": None}
    print("UNRELATED_JSON_VALUE_IGNORED: PASS")

    fw.inspect_set = lambda: json.dumps({
        "nftables": [
            {"set": {
                "family": "inet", "table": "filter",
                "name": "dynamic_block_v4",
                "elem": [
                    {"elem": {"val": "9.9.9.9", "expires": 30}},
                    {"elem": {"val": "9.9.9.9", "expires": 20}}
                ]
            }}
        ]
    })
    try:
        fw.inspect_block_details("9.9.9.9")
    except fw.FirewallError as exc:
        assert str(exc) == "nft_output_ambiguous"
        print("DUPLICATE_ELEMENT_REJECTED: PASS")
    else:
        raise AssertionError("duplicate_element_accepted")

    fw.inspect_set = lambda: json.dumps({
        "nftables": [
            {"set": {
                "family": "inet", "table": "filter",
                "name": "dynamic_block_v4",
                "elem": [{"elem": {"val": "9.9.9.9"}}]
            }}
        ]
    })
    try:
        fw.inspect_block_details("9.9.9.9")
    except fw.FirewallError as exc:
        assert str(exc) == "nft_expiry_unverifiable"
        print("MISSING_EXPIRY_REJECTED: PASS")
    else:
        raise AssertionError("missing_expiry_accepted")
finally:
    fw.inspect_set = real_inspect

added = fw.block_ip("9.9.9.9", 60)
assert added["present"] is True
assert type(added["expires_seconds"]) is int
assert 0 <= added["expires_seconds"] <= 60
print("BLOCK_ADD_AND_VERIFY: PASS")

try:
    fw.block_ip("9.9.9.9", 60)
except fw.FirewallError as exc:
    assert str(exc) == "block_already_exists"
    print("DUPLICATE_BLOCK_REJECTED: PASS")
else:
    raise AssertionError("duplicate_block_accepted")

removed = fw.unblock_ip("9.9.9.9")
assert removed == {"present": False, "expires_seconds": None}
print("UNBLOCK_AND_VERIFY: PASS")

try:
    fw.unblock_ip("9.9.9.9")
except fw.FirewallError as exc:
    assert str(exc) == "block_not_found"
    print("MISSING_BLOCK_REJECTED: PASS")
else:
    raise AssertionError("missing_block_accepted")

print("RESULT: 7/7 PASS")
print("TEST_NAMESPACE_ONLY: true")
PY
