# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 4: Separating the Approver from the Executor
# Section: 4.2 Adjusting the Tests
# Run on: VM 230
# Script 6 of chapter 4 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-manager/tests/test_execution_authorization_claim.py")
s = p.read_text()
old = "'action_approved', 'action_proposal', ?, 'principal-test')"
new = "'action_approved', 'action_proposal', ?, 'principal-approver')"
if s.count(old) != 1:
    raise SystemExit("Expected exactly one approval audit fixture")
p.write_text(s.replace(old, new, 1))
print("Separated test approver and executor principals")
PY
