# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 236 — Chapter 2: Multiple Verdicts
# Run on: LXC401
# Script 1 of chapter 2 in this part

sudo python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor-test/test_firewall_inspect_snapshot.py")
s = p.read_text()
needle = '\n\nif __name__ == "__main__":\n'
test = '''
    def test_rule_with_multiple_verdicts_is_rejected(self):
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
if s.count(needle) != 1:
    raise SystemExit("Expected insertion point not found; no changes made")
p.write_text(s.replace(needle, test + needle))
print("MULTIPLE_VERDICT_TEST_ADDED")
PY
