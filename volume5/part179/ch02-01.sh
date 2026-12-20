# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 179 — Chapter 2: The Entry to active
# Section: 2.1 Adding Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_firewall_lifecycle.py")
s = p.read_text()
needle = '''    def test_illegal_transition_rejected(self):
'''
addition = '''    def test_active_requires_dedicated_firewall_verification(self):
        self.register_outbox()
        self.conn.execute("BEGIN")
        self.create()

        for expected, event_id in (
            ("pending", "44444444-4444-4444-8444-444444444444"),
            ("unknown", "55555555-5555-4555-8555-555555555555"),
        ):
            with self.subTest(expected=expected):
                if expected == "unknown":
                    self.conn.execute(
                        "UPDATE firewall_lifecycle SET status='unknown' "
                        "WHERE operation_id=?",
                        (self.OPERATION_ID,),
                    )
                with self.assertRaises(FirewallLifecycleError):
                    self.transition(expected, "active", event_id)

        self.conn.rollback()

'''
if s.count(needle) != 1:
    raise SystemExit("Insertion point mismatch; no change made")
if "test_active_requires_dedicated_firewall_verification" in s:
    raise SystemExit("Regression test already exists; no change made")
p.write_text(s.replace(needle, addition + needle, 1))
print("ADDED: generic active transition must require dedicated verification")
PY
