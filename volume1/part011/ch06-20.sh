# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 6: Data Types (Schemas)
# Section: 6.4 Action Candidates (action.py)
# Run on: VM 230 ai-defense-manager (root)
# Script 20 of chapter 6 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -B - <<'PY'
import sys
from uuid import uuid4

sys.path.insert(0, "/opt/ai-defense-manager")

from app.schemas.action import ActionProposal

analysis_id = uuid4()
event_ids = [uuid4(), uuid4()]

base = {
    "source_analysis_id": analysis_id,
    "evidence_event_ids": event_ids,
}

ActionProposal(**{
    **base,
    "action_type": "notify",
})
print("NOTIFY_ACTION_OK")

ActionProposal(**{
    **base,
    "action_type": "temporary_block_ip",
    "target_ip": "8.8.8.8",
    "ttl_seconds": 300,
})
print("PUBLIC_IP_BLOCK_PENDING_OK")

def must_reject(name, payload):
    try:
        ActionProposal(**payload)
    except ValueError:
        print(f"{name}_REJECTED")
    else:
        raise AssertionError(f"{name}_WAS_ACCEPTED")

must_reject("PRIVATE_IP", {
    **base,
    "action_type": "temporary_block_ip",
    "target_ip": "192.168.0.1",
    "ttl_seconds": 300,
})

must_reject("PREAPPROVED_BLOCK", {
    **base,
    "action_type": "temporary_block_ip",
    "target_ip": "8.8.8.8",
    "ttl_seconds": 300,
    "approval_status": "approved",
})

must_reject("INSUFFICIENT_EVIDENCE", {
    **base,
    "evidence_event_ids": [event_ids[0]],
    "action_type": "temporary_block_ip",
    "target_ip": "8.8.8.8",
    "ttl_seconds": 300,
})

print("ALL_ACTION_TESTS_PASSED")
PY
