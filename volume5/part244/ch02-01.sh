# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 244 — Chapter 2: Going Through over SSH
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && AIDM_FIREWALL_EVIDENCE_PUBLIC_KEY_FILE=/etc/ai-defense-manager/credentials/firewall-evidence-test-ed25519.pub /opt/ai-defense-manager/venv/bin/python - <<'PY'
import base64
import json
import re
import secrets
import subprocess
import sys
import time
import uuid
from pathlib import Path
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

def stop(reason):
    print("TEST_STOP=", reason, flush=True)
    sys.exit(1)

def canonical(obj):
    return json.dumps(obj, sort_keys=True, separators=(",", ":"),
                      ensure_ascii=False, allow_nan=False).encode()

ssh = [
    "timeout", "12s", "ssh", "-T",
    "-i", "/etc/ai-defense-manager/credentials/firewall-executor-test_ed25519",
    "-o", "BatchMode=yes", "-o", "IdentitiesOnly=yes",
    "-o", "StrictHostKeyChecking=yes",
    "-o", "UserKnownHostsFile=/etc/ai-defense-manager/credentials/firewall-executor_known_hosts",
    "-o", "ConnectTimeout=5", "-o", "ConnectionAttempts=1",
    "-o", "ClearAllForwardings=yes",
    "firewall-executor-test@192.168.0.250",
]

def call(request, label):
    raw = json.dumps(request, separators=(",", ":"),
                     ensure_ascii=False).encode()
    if len(raw) > 4096:
        stop(label + "_REQUEST_TOO_LARGE")
    try:
        p = subprocess.run(ssh, input=raw, capture_output=True, timeout=14)
    except Exception as exc:
        stop(label + "_SSH_EXCEPTION_" + type(exc).__name__)
    print(label + "_SSH_RETURN_CODE=", p.returncode, flush=True)
    print(label + "_STDOUT_BYTES=", len(p.stdout), flush=True)
    try:
        result = json.loads(p.stdout.decode("utf-8"))
    except Exception:
        stop(label + "_INVALID_JSON")
    if not isinstance(result, dict):
        stop(label + "_INVALID_RESPONSE_TYPE")
    if p.returncode != 0:
        print(label + "_RESPONSE=", json.dumps(result), flush=True)
        stop(label + "_FAILED")
    return result

key_path = Path("/etc/ai-defense-manager/credentials/firewall-authorization-test-ed25519.pem")
st = key_path.stat()
if st.st_uid != 999 or st.st_gid != 988 or st.st_mode & 0o777 != 0o600:
    stop("TEST_PRIVATE_KEY_PERMISSIONS_INVALID")
try:
    key = serialization.load_pem_private_key(key_path.read_bytes(), password=None)
except Exception:
    stop("TEST_PRIVATE_KEY_LOAD_FAILED")
if not isinstance(key, Ed25519PrivateKey):
    stop("TEST_PRIVATE_KEY_TYPE_INVALID")

now = int(time.time())
operation_id = str(uuid.uuid4())
payload = {
    "version": 1,
    "issuer": "vm230-ai-defense-manager",
    "audience": "lxc401-firewall-executor",
    "operation_id": operation_id,
    "jti": secrets.token_hex(32),
    "approval_id": "test-" + str(uuid.uuid4()),
    "audit_id": "test-" + str(uuid.uuid4()),
    "ip": "8.8.8.8",
    "ttl": 300,
    "issued_at": now,
    "token_expires_at": now + 60,
    "block_expires_at": now + 300,
}
signature = key.sign(b"FWAUTH1\n" + canonical(payload))
envelope = {
    "payload": payload,
    "signature": base64.b64encode(signature).decode("ascii"),
}

# Important: the Executor requires the token as a JSON string, not a JSON object.
token_text = json.dumps(envelope, separators=(",", ":"), ensure_ascii=False)

print("OPERATION_ID=", operation_id, flush=True)
auth = call({"action": "authorize", "token": token_text}, "AUTHORIZE")

if (auth.get("ok") is not True or auth.get("action") != "authorize"
        or auth.get("operation_id") != operation_id
        or auth.get("status") != "authorized"
        or auth.get("mutated") is not False):
    stop("AUTHORIZATION_RESPONSE_INVALID")

digest = auth.get("request_digest")
if not isinstance(digest, str) or not re.fullmatch(r"[0-9a-f]{64}", digest):
    stop("AUTHORIZATION_DIGEST_INVALID")
print("AUTHORIZATION_REGISTERED=True", flush=True)
print("REQUEST_DIGEST=", digest, flush=True)
print("TOKEN_NOT_PRINTED=True", flush=True)

claim_id = str(uuid.uuid4())
claim = call({
    "action": "claim",
    "operation_id": operation_id,
    "request_digest": digest,
    "claim_id": claim_id,
}, "CLAIM")

if (claim.get("ok") is not True or claim.get("action") != "claim"
        or claim.get("operation_id") != operation_id
        or claim.get("claim_id") != claim_id
        or claim.get("request_digest") != digest
        or type(claim.get("claimed_at")) is not int
        or type(claim.get("lease_expires_at")) is not int
        or claim["lease_expires_at"] - claim["claimed_at"] != 30):
    stop("CLAIM_RESPONSE_INVALID")

print("CLAIM_ACQUIRED=True", flush=True)
print("CLAIM_ID=", claim_id, flush=True)

if int(time.time()) >= claim["lease_expires_at"]:
    stop("CLAIM_EXPIRED_BEFORE_INSPECT")

nonce = secrets.token_hex(32)
inspect = call({
    "action": "inspect",
    "operation_id": operation_id,
    "request_digest": digest,
    "claim_id": claim_id,
    "nonce": nonce,
}, "INSPECT")

if inspect.get("ok") is not True or inspect.get("action") != "inspect":
    stop("INSPECT_RESPONSE_INVALID")
if inspect.get("mutated") is not False:
    stop("INSPECT_MUTATION_FLAG_INVALID")

raw = json.dumps(inspect, separators=(",", ":"),
                 ensure_ascii=False).encode()

from app.services.firewall_inspect_evidence import verify_inspect_json
try:
    verified = verify_inspect_json(
        raw,
        operation_id=operation_id,
        request_digest=digest,
        claim_id=claim_id,
        nonce=nonce,
    )
except Exception as exc:
    stop("EVIDENCE_VERIFY_FAILED_" + type(exc).__name__)

if not isinstance(verified, dict):
    stop("VERIFIED_EVIDENCE_INVALID")
if (verified.get("authorization_state") != "active"
        or verified.get("claim_state") != "active"
        or verified.get("mutated") is not False
        or verified.get("operation_id") != operation_id
        or verified.get("request_digest") != digest
        or verified.get("claim_id") != claim_id
        or verified.get("nonce") != nonce):
    stop("VERIFIED_EVIDENCE_BINDING_OR_STATE_INVALID")

print("AUTHORIZATION_STATE=active", flush=True)
print("CLAIM_STATE=active", flush=True)
print("FIREWALL_STATE=", verified.get("firewall_state"), flush=True)
print("FIREWALL_MUTATED=False", flush=True)
print("SNAPSHOT_ID=", verified.get("snapshot_id"), flush=True)
print("REAL_SSH_TEST_INSPECT_VERIFY_PASS", flush=True)
PY
