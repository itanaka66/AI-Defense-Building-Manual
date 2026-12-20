# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 179 — Chapter 2: The Entry to active
# Section: 2.2 Fixing
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_lifecycle.py")
s = p.read_text()
old = '''TRANSITIONS = {
    "pending": frozenset({"active", "unknown"}),
    "active": frozenset({"expiry_observed", "recovery_required"}),
    "expiry_observed": frozenset({"verifying", "recovery_required"}),
    "verifying": frozenset({"completed", "recovery_required"}),
    "unknown": frozenset({"active", "verifying", "recovery_required"}),
    "recovery_required": frozenset({"verifying"}),
    "completed": frozenset(),
}
'''
new = '''TRANSITIONS = {
    "pending": frozenset({"unknown"}),
    "active": frozenset({"expiry_observed", "recovery_required"}),
    "expiry_observed": frozenset({"verifying", "recovery_required"}),
    "verifying": frozenset({"completed", "recovery_required"}),
    "unknown": frozenset({"verifying", "recovery_required"}),
    "recovery_required": frozenset({"verifying"}),
    "completed": frozenset(),
}
'''
if s.count(old) != 1:
    raise SystemExit("TRANSITIONS block mismatch; no change made")
s = s.replace(old, new, 1)
p.write_text(s)

p = Path("tests/test_firewall_lifecycle.py")
s = p.read_text()
old = '''        self.transition(
            "pending", "active", "44444444-4444-4444-8444-444444444444"
        )
        self.transition(
            "active", "expiry_observed",
'''
new = '''        self.conn.execute(
            "UPDATE firewall_lifecycle SET status='active' WHERE operation_id=?",
            (self.OPERATION_ID,),
        )
        self.transition(
            "active", "expiry_observed",
'''
if s.count(old) != 1:
    raise SystemExit("Valid-path setup mismatch; lifecycle file changed but test file not changed")
s = s.replace(old, new, 1)
old_count = '''            ).fetchone()[0],
            5,
        )
'''
new_count = '''            ).fetchone()[0],
            4,
        )
'''
if s.count(old_count) != 1:
    raise SystemExit("Event count assertion mismatch; lifecycle file and test setup changed")
s = s.replace(old_count, new_count, 1)
p.write_text(s)
print("PATCHED: generic Lifecycle transitions cannot enter active; downstream path uses an active test fixture")
PY
