# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 224 — Chapter 4: Checking State Combinations
# Run on: VM 230
# Script 4 of chapter 4 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-manager/app/services/firewall_inspect_evidence.py")
s = p.read_text()
old = '''    if payload.get("authorization_state") not in {"active", "expired", "invalid"}:
        raise FirewallInspectEvidenceError("invalid_authorization_state")
    if payload.get("claim_state") not in {"active", "expired", "invalid"}:
        raise FirewallInspectEvidenceError("invalid_claim_state")
'''
new = '''    authorization_state = payload.get("authorization_state")
    if not isinstance(authorization_state, str) or authorization_state not in {"active", "expired", "invalid"}:
        raise FirewallInspectEvidenceError("invalid_authorization_state")
    claim_state = payload.get("claim_state")
    if not isinstance(claim_state, str) or claim_state not in {"active", "expired", "invalid"}:
        raise FirewallInspectEvidenceError("invalid_claim_state")
'''
if s.count(old) != 1:
    raise SystemExit("ABORT: expected validation block not found exactly once")
p.write_text(s.replace(old, new))
print("State enum type validation updated")
PY
