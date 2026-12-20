# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 225 — Chapter 2: Checking the Behavior
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && /opt/ai-defense-manager/venv/bin/python - <<'PY'
from unittest.mock import patch, Mock
from app.services import firewall_claim_transport as t

record = {
    "operation_id": "11111111-1111-4111-8111-111111111111",
    "request_digest": "a" * 64,
    "claim_id": "22222222-2222-4222-8222-222222222222",
}
completed = Mock(returncode=255, stdout=b"", stderr=b"mock failure")

with patch.object(t, "_ssh_arguments", return_value=["mock-ssh"]), \
     patch.object(t.subprocess, "run", return_value=completed), \
     patch.object(t, "verify_inspect_json") as verify_mock:
    try:
        t.inspect_claim_record(record)
    except t.FirewallClaimTransportError as exc:
        assert "evidence was not accepted" in str(exc)
        print("ssh_nonzero_rejected: OK")
    else:
        raise AssertionError("Nonzero SSH exit was not rejected")
    verify_mock.assert_not_called()
    print("verification_not_called: OK")
PY
