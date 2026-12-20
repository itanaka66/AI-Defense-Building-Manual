# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 239 — Chapter 1: Reproducing the Gap
# Run on: LXC401
# Script 2 of chapter 1 in this part

sudo /usr/bin/python3 - <<'PY'
from pathlib import Path
import ast

p = Path("/usr/local/libexec/firewall-executor-test/test_executor_production_inspect.py")
source = p.read_text()
anchor = '''    def test_claim_mismatch_rejected_before_snapshot(self):
'''
addition = '''    def test_snapshot_membership_true_with_no_expiry_is_rejected(self):
        snapshot = dict(self.snapshot)
        snapshot.update({"membership": True, "remaining_seconds": None})
        code, result = self.invoke(snapshot=snapshot)
        self.assertEqual(code, 4)
        self.assertEqual(result["error"], "nft_snapshot_membership_inconsistent")

    def test_snapshot_membership_false_with_positive_expiry_is_rejected(self):
        snapshot = dict(self.snapshot)
        snapshot.update({"membership": False, "remaining_seconds": 120})
        code, result = self.invoke(snapshot=snapshot)
        self.assertEqual(code, 4)
        self.assertEqual(result["error"], "nft_snapshot_membership_inconsistent")

'''
if source.count(anchor) != 1:
    raise SystemExit("ANCHOR_COUNT_INVALID")
updated = source.replace(anchor, addition + anchor)
ast.parse(updated)
p.write_text(updated)
print("MEMBERSHIP_CONSISTENCY_TESTS_ADDED_AST_PARSE_PASS")
PY
