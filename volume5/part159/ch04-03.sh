# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 4: Separating the Approver from the Executor
# Section: 4.1 Adding the Principal Comparison
# Run on: VM 230
# Script 3 of chapter 4 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-manager/app/services/execution_gateway.py")
s = p.read_text()
old = "or approval_principal_id != executor_principal_id"
new = "or approval_principal_id == executor_principal_id"
if s.count(old) != 1:
    raise SystemExit("Expected exactly one principal comparison")
p.write_text(s.replace(old, new, 1))
print("Corrected approver/executor principal comparison")
PY
