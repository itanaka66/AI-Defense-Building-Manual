# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 6: Data Types (Schemas)
# Section: 6.3 AI Analysis Results (analysis_proposal.py)
# Run on: VM 230 ai-defense-manager (root)
# Script 14 of chapter 6 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -B - <<'PY'
import sys
from uuid import uuid4

sys.path.insert(0, "/opt/ai-defense-manager")

from app.schemas.analysis_proposal import AIAnalysisProposal

base = {
    "summary": "Repeated suspicious authentication attempts",
    "severity": "high",
    "confidence": 0.95,
    "evidence_event_ids": [uuid4(), uuid4()],
    "recommended_action": "human_review",
    "requires_human_approval": True,
    "reasoning": "Multiple correlated security events",
}

normal = AIAnalysisProposal(**{
    **base,
    "evidence_event_ids": [base["evidence_event_ids"][0]],
})
print("NORMAL_PROPOSAL_OK")

block = AIAnalysisProposal(**{
    **base,
    "recommended_action": "temporary_block_ip",
    "target_ip": "8.8.8.8",
    "ttl_seconds": 300,
})
print("PUBLIC_IP_BLOCK_PROPOSAL_OK")

try:
    AIAnalysisProposal(**{
        **base,
        "recommended_action": "temporary_block_ip",
        "target_ip": "192.168.0.1",
        "ttl_seconds": 300,
    })
    print("FAILED: PRIVATE_IP_ACCEPTED")
except ValueError:
    print("PRIVATE_IP_REJECTED")
PY
