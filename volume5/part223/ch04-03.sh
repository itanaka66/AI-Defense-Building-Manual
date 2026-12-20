# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 223 — Chapter 4: Checking with the Production Key Pair
# Run on: LXC401
# Script 3 of chapter 4 in this part

PYTHONPATH=/usr/local/libexec python3 - <<'PY'
from pathlib import Path
from cryptography.hazmat.primitives import serialization
from firewall_inspect_signing import load_private_key, create_envelope, verify_envelope

private_key = load_private_key("/etc/firewall-executor/inspect-ed25519.pem")
public_key = serialization.load_pem_public_key(
    Path("/etc/firewall-executor/inspect-ed25519.pub").read_bytes()
)
payload = {
    "operation_id": "synthetic-operation",
    "request_digest": "a" * 64,
    "claim_id": "synthetic-claim",
    "nonce": "b" * 64,
    "issued_at": 1797650000,
    "mutated": False,
}
envelope = create_envelope(payload, private_key, "lxc401-inspect-ed25519-v1")
verified = verify_envelope(
    envelope, public_key, "lxc401-inspect-ed25519-v1",
    {
        "operation_id": "synthetic-operation",
        "request_digest": "a" * 64,
        "claim_id": "synthetic-claim",
        "nonce": "b" * 64,
    },
)
assert verified == payload
print("production_key_load: OK")
print("signature_create: OK")
print("signature_verify: OK")
print("request_binding: OK")
print("mutated: False")
PY
