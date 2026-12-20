# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 225 — Chapter 1: Adding the Function
# Run on: VM 230
# Script 1 of chapter 1 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-manager/app/services/firewall_claim_transport.py")
s = p.read_text()

anchor = "import re\nimport sqlite3\n"
replacement = "import re\nimport secrets\nimport sqlite3\n"
if s.count(anchor) != 1:
    raise SystemExit("ABORT: import anchor mismatch")
s = s.replace(anchor, replacement, 1)

anchor = "from app.services.firewall_claim_outbox import (\n"
replacement = (
    "from app.services.firewall_inspect_evidence import (\n"
    "    FirewallInspectEvidenceError,\n"
    "    verify_inspect_json,\n"
    ")\n"
    "from app.services.firewall_claim_outbox import (\n"
)
if s.count(anchor) != 1:
    raise SystemExit("ABORT: verifier import anchor mismatch")
s = s.replace(anchor, replacement, 1)

addition = '''

def inspect_claim_record(record):
    """Fetch and cryptographically verify read-only firewall Inspect evidence."""
    operation_id, request_digest, claim_id = _validate_record(record)
    nonce = secrets.token_hex(32)

    request = json.dumps(
        {
            "action": "inspect",
            "operation_id": operation_id,
            "request_digest": request_digest,
            "claim_id": claim_id,
            "nonce": nonce,
        },
        sort_keys=True,
        separators=(",", ":"),
        ensure_ascii=False,
        allow_nan=False,
    ).encode("utf-8")

    try:
        completed = subprocess.run(
            _ssh_arguments(),
            input=request,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            timeout=SSH_TIMEOUT_SECONDS,
            check=False,
            close_fds=True,
            shell=False,
        )
    except subprocess.TimeoutExpired as exc:
        raise FirewallClaimTransportError(
            "Inspect SSH request timed out; outcome is unknown and automatic retry is prohibited"
        ) from exc
    except OSError as exc:
        raise FirewallClaimTransportError(
            "Inspect SSH transport could not start"
        ) from exc

    if completed.returncode != 0:
        raise FirewallClaimTransportError(
            "Inspect SSH request failed; evidence was not accepted"
        )

    try:
        return verify_inspect_json(
            completed.stdout,
            operation_id=operation_id,
            request_digest=request_digest,
            claim_id=claim_id,
            nonce=nonce,
        )
    except FirewallInspectEvidenceError as exc:
        raise FirewallClaimTransportError(
            "Inspect evidence verification failed"
        ) from exc
'''

if "def inspect_claim_record(record):" in s:
    raise SystemExit("ABORT: Inspect transport already exists")

p.write_text(s + addition)
print("Inspect transport function added")
PY
