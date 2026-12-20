# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 236 — Chapter 3: Set References with Repeated @
# Run on: LXC401
# Script 1 of chapter 3 in this part

sudo python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor-test/test_firewall_inspect_snapshot.py")
s = p.read_text()
needle = '\n    def test_invalid_target_is_rejected_before_snapshot_read(self):\n'
test = '''
    def test_dynamic_drop_rejects_multiple_at_prefixes(self):
        items = base_items(set_present=True, drop_present=True)
        items[2]["rule"]["expr"][0]["match"]["right"] = "@@dynamic_block_v4"

        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_dynamic_rule_invalid",
        ):
            self.inspect_with_items(items)
'''
if s.count(needle) != 1:
    raise SystemExit("Expected insertion point not found; no changes made")
p.write_text(s.replace(needle, test + needle))
print("MULTIPLE_AT_PREFIX_TEST_ADDED")
PY
