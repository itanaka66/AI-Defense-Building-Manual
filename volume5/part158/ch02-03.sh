# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 158 — Chapter 2: Fixing the Approval Process
# Section: 2.3 The Response Model
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("app/api/approvals.py")
s = p.read_text()

old = '''class ApprovalDecisionResponse(BaseModel):
    proposal_id: UUID
    decision: str
    decided_by: str
    decided_at: str
'''
new = '''class ApprovalDecisionResponse(BaseModel):
    proposal_id: UUID
    approval_id: UUID
    audit_id: str
    decision: str
    decided_by: str
    decided_at: str
'''
if s.count(old) != 1:
    raise SystemExit("ABORT: response model did not match exactly once")

s = s.replace(old, new)
compile(s, str(p), "exec")
p.write_text(s)
print("APPROVAL_RESPONSE_MODEL_PATCHED")
PY
