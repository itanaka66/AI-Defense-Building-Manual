# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 238 — Chapter 1: Reproducing the Gap
# Run on: LXC401
# Script 3 of chapter 1 in this part

sudo python3 - <<'PY'
from pathlib import Path
import ast

path = Path("/usr/local/libexec/firewall-executor-test/test_firewall_inspect_snapshot.py")
source = path.read_text()
marker = '''    def test_invalid_target_is_rejected_before_snapshot_read(self):
'''
addition = '''    def test_untagged_rule_referencing_dynamic_set_is_rejected(self):
        items = base_items(set_present=True, drop_present=True)
        untagged = dynamic_drop_rule(handle=30)
        untagged["rule"].pop("comment")
        items.append(untagged)

        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_set_reference_ambiguous",
        ):
            self.inspect_with_items(items)

'''
if source.count(marker) != 1:
    raise SystemExit("PATCH_ABORT: insertion marker count is not 1")
updated = source.replace(marker, addition + marker, 1)
ast.parse(updated)
compile(updated, str(path), "exec")
path.write_text(updated)
print("TEST_PATCH_APPLIED_AST_PARSE_PASS")
PY
