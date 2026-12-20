# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 223 — Chapter 2: Checking with a Copy of the Production Executor
# Section: 2.2 Adding the Signature
# Run on: LXC401
# Script 6 of chapter 2 in this part

PYTHONPATH=/usr/local/libexec python3 - <<'PY'
import importlib.util
from importlib.machinery import SourceFileLoader
from pathlib import Path
from cryptography.hazmat.primitives import serialization
from firewall_inspect_signing import verify_envelope

path = "/usr/local/libexec/firewall-executor-test/firewall-executor-inspect-signing"
loader = SourceFileLoader("executor_test", path)
spec = importlib.util.spec_from_loader("executor_test", loader)
module = importlib.util.module_from_spec(spec)
loader.exec_module(module)

module.inspect_operation_id = "synthetic-operation"
module.inspect_request_digest = "a" * 64
module.inspect_claim_id = "synthetic-claim"
module.inspect_nonce = "b" * 64
captured = []
module.output = lambda value: captured.append(value)

module.signed_inspect_output({
    "authorization": {
        "operation_id": "synthetic-operation",
        "request_digest": "a" * 64,
        "claim": {"claim_id": "synthetic-claim"},
    },
    "authorization_state": "active",
    "claim_state": "active",
    "firewall_state": "set_absent",
    "set_membership": False,
    "candidate_drop_rule": None,
    "effective_blocked": None,
})

response = captured[0]
pub = serialization.load_pem_public_key(
    Path("/etc/firewall-executor/inspect-ed25519.pub").read_bytes()
)
payload = verify_envelope(
    response["evidence"], pub, "lxc401-inspect-ed25519-v1",
    {
        "operation_id": "synthetic-operation",
        "request_digest": "a" * 64,
        "claim_id": "synthetic-claim",
        "nonce": "b" * 64,
    },
)
assert response["ok"] is True and response["mutated"] is False
assert payload["effective_blocked"] is None
print("synthetic_signing: OK")
print("signature_verification: OK")
print("request_binding: OK")
print("mutated: False")
PY
