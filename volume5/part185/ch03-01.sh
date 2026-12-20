# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 185 — Chapter 3: Sending from VM 230
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c '
import base64, hashlib, json, subprocess, time, uuid
from app.services.firewall_authorization_signer import _load_private_key, DOMAIN, _canonical_json, ISSUER, AUDIENCE
from app.services.firewall_authorization_transport import _ssh_arguments

issued = int(time.time())
payload = {
    "version": 1,
    "issuer": ISSUER,
    "audience": AUDIENCE,
    "operation_id": str(uuid.uuid4()),
    "jti": hashlib.sha256(uuid.uuid4().bytes).hexdigest(),
    "approval_id": "cross-host-verify-only-test",
    "audit_id": "cross-host-verify-only-test",
    "ip": "8.8.8.8",
    "ttl": 300,
    "issued_at": issued,
    "token_expires_at": issued + 60,
    "block_expires_at": issued + 300,
}
signature = _load_private_key().sign(DOMAIN + _canonical_json(payload))
token = json.dumps(
    {"payload": payload, "signature": base64.b64encode(signature).decode("ascii")},
    sort_keys=True, separators=(",", ":"), ensure_ascii=False
)
request = json.dumps(
    {"action": "verify_only", "token": token},
    sort_keys=True, separators=(",", ":"), ensure_ascii=False
).encode("utf-8")

result = subprocess.run(
    _ssh_arguments(), input=request, stdout=subprocess.PIPE,
    stderr=subprocess.PIPE, timeout=12, check=False, close_fds=True, shell=False
)
print("ssh_returncode=" + str(result.returncode))
print("executor_response=" + result.stdout.decode("utf-8", "replace").strip())
if result.stderr:
    print("ssh_stderr=" + result.stderr.decode("utf-8", "replace")[:500])
if result.returncode != 0:
    raise SystemExit("cross_host_verification=FAIL")
response = json.loads(result.stdout)
expected_digest = hashlib.sha256(_canonical_json(payload)).hexdigest()
if (
    response.get("ok") is not True
    or response.get("verified") is not True
    or response.get("operation_id") != payload["operation_id"]
    or response.get("request_digest") != expected_digest
    or response.get("mutated") is not False
):
    raise SystemExit("cross_host_verification=FAIL")
print("cross_host_signature_verification=PASS")
print("operation_id=" + payload["operation_id"])
print("request_digest_match=PASS")
print("database_registration=NOT_PERFORMED")
print("firewall_mutation=NOT_PERFORMED")
'
