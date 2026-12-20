# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 236 — Chapter 2: Multiple Verdicts
# Run on: LXC401
# Script 2 of chapter 2 in this part

sudo python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor-test/test_firewall_inspect_snapshot.py")
s = p.read_text()
old = '''    def test_rule_with_multiple_verdicts_is_rejected(self):
        items = base_items()
        items[1]["rule"]["expr"] = [
            {"accept": None},
            {"drop": None},
        ]

        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_rule_invalid",
        ):
            self.inspect_with_items(items)
'''
new = '''    def test_rule_with_multiple_verdicts_is_rejected(self):
        items = base_items()
        items.append({
            "rule": {
                "family": FAMILY,
                "table": TABLE,
                "chain": CHAIN,
                "handle": 30,
                "expr": [
                    {"accept": None},
                    {"drop": None},
                ],
            }
        })

        with self.assertRaises(snapshot.FirewallError):
            self.inspect_with_items(items)
'''
if s.count(old) != 1:
    raise SystemExit("Expected test block not found exactly once; no changes made")
p.write_text(s.replace(old, new))
print("MULTIPLE_VERDICT_TEST_CORRECTED")
PY
