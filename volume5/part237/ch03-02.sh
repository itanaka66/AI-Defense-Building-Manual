# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 237 — Chapter 3: The Upper Bound of the Remaining Time
# Run on: LXC401
# Script 2 of chapter 3 in this part

sudo python3 - <<'PY'
from pathlib import Path
import ast

path = Path("/usr/local/libexec/firewall-executor-test/test_firewall_inspect_snapshot.py")
source = path.read_text()
needle = '''    def test_invalid_element_expiry_is_rejected(self):
        items = base_items(
            set_present=True,
            target_present=True,
            drop_present=True,
        )
        items[1]["set"]["elem"][0]["elem"]["expires"] = -1

        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_expiry_invalid",
        ):
            self.inspect_with_items(items)
'''
addition = needle + '''
    def test_element_expiry_greater_than_timeout_is_rejected(self):
        items = base_items(
            set_present=True,
            target_present=True,
            expires=121,
            drop_present=True,
        )

        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_expiry_invalid",
        ):
            self.inspect_with_items(items)
'''
count = source.count(needle)
if count != 1:
    raise SystemExit(f"ABORT: expected one insertion point, found {count}")
updated = source.replace(needle, addition, 1)
ast.parse(updated)
path.write_text(updated)
print("TEST_ADDED_AST_PARSE_PASS")
PY
