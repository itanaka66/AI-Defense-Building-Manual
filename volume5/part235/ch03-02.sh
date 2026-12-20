# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 235 — Chapter 3: Sets with the Same Name in Other Tables
# Run on: LXC401
# Script 2 of chapter 3 in this part

sudo python3 - <<'PY'
from pathlib import Path

path = Path("/usr/local/libexec/firewall-executor-test/test_firewall_inspect_snapshot.py")
source = path.read_text()

anchor = '''    def test_duplicate_set_is_rejected(self):
'''
addition = '''    def test_same_named_set_in_other_table_is_ignored(self):
        items = base_items()
        foreign_set = {
            "family": FAMILY,
            "table": "other",
            "name": SET,
            "type": "ipv4_addr",
            "handle": 50,
            "flags": ["timeout"],
            "timeout": 900,
        }
        items.append({"set": foreign_set})

        result = self.inspect_with_items(items)
        self.assertFalse(result["set_present"])
        self.assertFalse(result["installed"])

    def test_same_named_set_in_other_family_is_ignored(self):
        items = base_items()
        foreign_set = {
            "family": "ip",
            "table": TABLE,
            "name": SET,
            "type": "ipv4_addr",
            "handle": 50,
            "flags": ["timeout"],
            "timeout": 900,
        }
        items.append({"set": foreign_set})

        result = self.inspect_with_items(items)
        self.assertFalse(result["set_present"])
        self.assertFalse(result["installed"])

    def test_tagged_rule_in_other_table_is_ignored(self):
        items = base_items()
        foreign_rule = dynamic_drop_rule(handle=50)
        foreign_rule["rule"]["table"] = "other"
        items.append(foreign_rule)

        result = self.inspect_with_items(items)
        self.assertFalse(result["rule_present"])
        self.assertFalse(result["installed"])

'''
if source.count(anchor) != 1:
    raise SystemExit("PATCH_ABORTED: test insertion point mismatch")
source = source.replace(anchor, addition + anchor, 1)
path.write_text(source)
print("FOREIGN_SCOPE_TESTS_ADDED")
PY
