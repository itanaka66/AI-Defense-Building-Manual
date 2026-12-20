# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 236 — Chapter 1: Comment Type
# Run on: LXC401
# Script 2 of chapter 1 in this part

sudo python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor-test/test_firewall_inspect_snapshot.py")
s = p.read_text()
needle = '\n\nif __name__ == "__main__":\n'
test = '''
    def test_non_string_rule_comment_is_rejected(self):
        items = base_items()
        items[1]["rule"]["comment"] = 123

        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_rule_invalid",
        ):
            self.inspect_with_items(items)
'''
if s.count(needle) != 1:
    raise SystemExit("Expected insertion point not found; no changes made")
p.write_text(s.replace(needle, test + needle))
print("TEST_ADDED")
PY
