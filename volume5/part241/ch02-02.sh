# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 241 — Chapter 2: Set Identification
# Run on: LXC401
# Script 2 of chapter 2 in this part

cd /usr/local/libexec/firewall-executor-test && python3 - <<'PY'
import firewall_nftables as fw

base = {
    "family": fw.FAMILY,
    "table": fw.TABLE,
    "name": fw.SET,
    "type": "ipv4_addr",
    "handle": 2,
    "flags": ["timeout"],
    "timeout": fw.MAX_TTL,
}
foreign = dict(base, table="other", handle=50)

result = fw._inspect_snapshot_set([{"set": foreign}], "8.8.8.8")
assert result["set_present"] is False

result = fw._inspect_snapshot_set(
    [{"set": base}, {"set": foreign}], "8.8.8.8"
)
assert result["set_present"] is True
assert result["set_attributes"]["handle"] == 2

try:
    fw._inspect_snapshot_set(
        [{"set": base}, {"set": dict(base, handle=3)}], "8.8.8.8"
    )
except fw.FirewallError as exc:
    assert str(exc) == "nft_snapshot_set_identity_ambiguous", str(exc)
else:
    raise AssertionError("duplicate target-table set was accepted")

print("FOREIGN_TABLE_ONLY_IGNORED_PASS")
print("TARGET_AND_FOREIGN_SET_DISAMBIGUATION_PASS")
print("DUPLICATE_TARGET_TABLE_SET_REJECTED_PASS")
PY
