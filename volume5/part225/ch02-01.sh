# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 225 — Chapter 2: Checking the Behavior
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && /opt/ai-defense-manager/venv/bin/python - <<'PY'
import json
import re
from unittest.mock import patch, Mock
from app.services import firewall_claim_transport as t

record = {
    "operation_id": "11111111-1111-4111-8111-111111111111",
    "request_digest": "a" * 64,
    "claim_id": "22222222-2222-4222-8222-222222222222",
}
payload = {"mutated": False, "effective_blocked": None}
completed = Mock(returncode=0, stdout=b'{}', stderr=b'')

with patch.object(t, "_ssh_arguments", return_value=["mock-ssh"]), \
     patch.object(t.subprocess, "run", return_value=completed) as run_mock, \
     patch.object(t, "verify_inspect_json", return_value=payload) as verify_mock:
    result = t.inspect_claim_record(record)

args, kwargs = run_mock.call_args
request = json.loads(kwargs["input"].decode("utf-8"))
assert args == (["mock-ssh"],)
assert set(request) == {"action", "operation_id", "request_digest", "claim_id", "nonce"}
assert request["action"] == "inspect"
assert request["operation_id"] == record["operation_id"]
assert request["request_digest"] == record["request_digest"]
assert request["claim_id"] == record["claim_id"]
assert re.fullmatch(r"[0-9a-f]{64}", request["nonce"])
assert kwargs["shell"] is False
assert kwargs["timeout"] == t.SSH_TIMEOUT_SECONDS
verify_mock.assert_called_once_with(
    b"{}",
    operation_id=record["operation_id"],
    request_digest=record["request_digest"],
    claim_id=record["claim_id"],
    nonce=request["nonce"],
)
assert result is payload
print("request_fields: OK")
print("nonce_format: OK")
print("ssh_safety_options: OK")
print("verification_binding: OK")
print("return_verified_payload: OK")
PY
