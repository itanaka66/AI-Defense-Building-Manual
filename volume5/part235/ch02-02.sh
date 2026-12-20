# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 235 — Chapter 2: Blocking Rules in Other Chains
# Run on: LXC401
# Script 2 of chapter 2 in this part

sudo python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor-test/test_firewall_inspect_snapshot.py")
s = p.read_text()
anchor = "    def test_drop_rule_after_established_is_rejected(self):\n"
test = '''    def test_tagged_dynamic_rule_in_another_chain_is_rejected(self):
        items = base_items(
            set_present=True,
            target_present=True,
            drop_present=True,
        )
        items.append({
            "chain": {
                "family": FAMILY,
                "table": TABLE,
                "name": "forward",
                "handle": 3,
                "type": "filter",
            }
        })
        other_chain_rule = dynamic_drop_rule(handle=30)
        other_chain_rule["rule"]["chain"] = "forward"
        items.append(other_chain_rule)

        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_dynamic_rule_ambiguous",
        ):
            self.inspect_with_items(items)

'''
if anchor not in s:
    raise SystemExit("ABORT: insertion anchor not found")
if "test_tagged_dynamic_rule_in_another_chain_is_rejected" in s:
    raise SystemExit("ABORT: test already exists")
p.write_text(s.replace(anchor, test + anchor, 1))
print("CROSS_CHAIN_TEST_ADDED")
PY
