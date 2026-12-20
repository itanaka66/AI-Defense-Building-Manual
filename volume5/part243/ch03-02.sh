# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 243 — Chapter 3: Checking with Real Time
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && AIDM_FIREWALL_EVIDENCE_PUBLIC_KEY_FILE=/etc/ai-defense-manager/credentials/firewall-evidence-test-ed25519.pub /opt/ai-defense-manager/venv/bin/python - <<'PY'
import json
import subprocess
import time
from app.services.firewall_inspect_evidence import verify_inspect_json

operation_id = "49c4ad3f-b0ad-4f7f-bd45-5162e218f7d9"
request_digest = "537c8267d04a0b8e380dc9f2e0583e11998c29f86e64991d6f8d94c51980c5ee"
claim_id = "8f40189d-8dab-4d44-a161-8c9d12119f43"
nonce = "a89631b9b3cce2593990c926b01b82df6f4c620b1ab89484c5d2a0860c68eaed"

request = {
    "action": "inspect",
    "operation_id": operation_id,
    "request_digest": request_digest,
    "claim_id": claim_id,
    "nonce": nonce,
}
ssh = [
    "/usr/bin/ssh", "-T",
    "-i", "/etc/ai-defense-manager/credentials/firewall-executor-test_ed25519",
    "-o", "BatchMode=yes",
    "-o", "IdentitiesOnly=yes",
    "-o", "StrictHostKeyChecking=yes",
    "-o", "UserKnownHostsFile=/etc/ai-defense-manager/credentials/firewall-executor_known_hosts",
    "-o", "ConnectTimeout=5",
    "-o", "ClearAllForwardings=yes",
    "firewall-executor-test@192.168.0.250",
]
r = subprocess.run(ssh, input=json.dumps(request).encode("utf-8"),
                   capture_output=True, timeout=20)
print("SSH_RETURN_CODE=", r.returncode)
print("STDOUT_TYPE=", type(r.stdout).__name__)
print("STDOUT_BYTES=", len(r.stdout))
print("STDERR_BYTES=", len(r.stderr))
if r.returncode != 0 or r.stderr:
    raise SystemExit("SSH_TRANSPORT_FAILED")
response = json.loads(r.stdout)
issued_at = response["evidence"]["payload"]["issued_at"]
print("ISSUED_AT=", issued_at)
print("AGE_SECONDS_BEFORE_VERIFY=", int(time.time()) - issued_at)
verified = verify_inspect_json(
    r.stdout,
    operation_id=operation_id,
    request_digest=request_digest,
    claim_id=claim_id,
    nonce=nonce,
)
print("LIVE_FRESHNESS_VERIFY_PASS")
print("VERIFIED_ISSUED_AT=", verified["issued_at"])
print("FIREWALL_MUTATED=", response["mutated"])
PY
