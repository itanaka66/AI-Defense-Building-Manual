# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 197 — Chapter 2: Querying and Settling on VM 230
# Section: 2.1 Adding the Process
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
import hashlib
import os
import pathlib
import tempfile

p = pathlib.Path("app/services/firewall_claim_transport.py")
original = p.read_text()
old_import = """    get_pending_claims,
    mark_claimed,
)"""
new_import = """    get_pending_claims,
    get_unknown_claims,
    mark_claimed,
)"""
if original.count(old_import) != 1:
    raise SystemExit("IMPORT_ANCHOR_COUNT_INVALID")
source = original.replace(old_import, new_import, 1)
if "def reconcile_unknown_claims(" in source:
    raise SystemExit("RECONCILIATION_ALREADY_EXISTS")

addition = '''

def _verify_claim_lookup_response(stdout, record):
    if not isinstance(stdout, bytes) or not 1 <= len(stdout) <= MAX_RESPONSE_BYTES:
        raise FirewallClaimTransportError("Claim lookup response size is invalid")

    try:
        response = json.loads(
            stdout.decode("utf-8"),
            object_pairs_hook=_reject_duplicate_keys,
            parse_constant=_reject_json_constant,
        )
    except (UnicodeDecodeError, json.JSONDecodeError, ValueError) as exc:
        raise FirewallClaimTransportError(
            "Claim lookup response is not valid strict JSON"
        ) from exc

    operation_id, request_digest, claim_id = _validate_record(record)
    expected_keys = {
        "ok", "action", "found", "operation_id", "request_digest",
        "claim", "database_mutated", "firewall_mutated",
    }
    if not isinstance(response, dict) or set(response) != expected_keys:
        raise FirewallClaimTransportError("Claim lookup response fields are invalid")

    if (
        response["ok"] is not True
        or response["action"] != "claim_lookup"
        or response["operation_id"] != operation_id
        or response["request_digest"] != request_digest
        or type(response["found"]) is not bool
        or response["database_mutated"] is not False
        or response["firewall_mutated"] is not False
    ):
        raise FirewallClaimTransportError("Claim lookup response verification failed")

    claim = response["claim"]
    if response["found"] is False:
        if claim is not None:
            raise FirewallClaimTransportError("Missing claim response contains claim data")
    else:
        if not isinstance(claim, dict) or set(claim) != {
            "claim_id", "claimed_at", "lease_expires_at"
        }:
            raise FirewallClaimTransportError("Claim lookup record fields are invalid")
        if (
            claim["claim_id"] != claim_id
            or type(claim["claimed_at"]) is not int
            or type(claim["lease_expires_at"]) is not int
            or claim["claimed_at"] <= 0
            or claim["lease_expires_at"] - claim["claimed_at"] != LEASE_SECONDS
        ):
            raise FirewallClaimTransportError("Claim lookup record verification failed")

    return json.dumps(
        response,
        sort_keys=True,
        separators=(",", ":"),
        ensure_ascii=False,
        allow_nan=False,
    )


def _lookup_claim_record(record):
    operation_id, request_digest, claim_id = _validate_record(record)
    request = json.dumps(
        {
            "action": "claim_lookup",
            "operation_id": operation_id,
            "request_digest": request_digest,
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
            "Read-only claim lookup timed out"
        ) from exc
    except OSError as exc:
        raise FirewallClaimTransportError(
            "Read-only claim lookup transport could not start"
        ) from exc

    if completed.returncode != 0:
        raise FirewallClaimTransportError("Read-only claim lookup failed")

    return _verify_claim_lookup_response(completed.stdout, record)


def reconcile_unknown_claims(*, limit=10):
    """Reconcile unknown claims using read-only remote lookup; never resend."""
    if type(limit) is not int or not 1 <= limit <= 100:
        raise FirewallClaimTransportError("Invalid claim limit")

    with _connection() as conn:
        records = get_unknown_claims(conn, limit=limit)

    result = {
        "selected": len(records),
        "confirmed": 0,
        "not_found": 0,
        "expired": 0,
        "unknown": 0,
        "failed": 0,
    }

    for record in records:
        try:
            operation_id, request_digest, claim_id = _validate_record(record)
            response_json = _lookup_claim_record(record)
            response = json.loads(response_json)

            if not response["found"]:
                result["not_found"] += 1
                result["unknown"] += 1
                continue

            now = int(time.time())
            claim = response["claim"]
            with _connection() as conn:
                conn.execute("BEGIN IMMEDIATE")
                confirmed = mark_claimed(
                    conn,
                    operation_id=operation_id,
                    request_digest=request_digest,
                    claim_id=claim_id,
                    claimed_at=claim["claimed_at"],
                    lease_expires_at=claim["lease_expires_at"],
                    response_json=response_json,
                    now=now,
                )
                conn.commit()

            if confirmed:
                result["confirmed"] += 1
            else:
                result["expired"] += 1

        except Exception:
            result["unknown"] += 1
            result["failed"] += 1

    return result
'''

source += addition
ast.parse(source)
backup = p.with_name(p.name + ".pre-reconcile")
if backup.exists():
    raise SystemExit("BACKUP_ALREADY_EXISTS")
backup.write_text(original)
os.chmod(backup, p.stat().st_mode & 0o777)
fd, temp_name = tempfile.mkstemp(prefix=p.name + ".", dir=str(p.parent))
try:
    with os.fdopen(fd, "w") as f:
        f.write(source)
        f.flush()
        os.fsync(f.fileno())
    ast.parse(pathlib.Path(temp_name).read_text())
    os.replace(temp_name, p)
except BaseException:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise
print("SOURCE_UPDATED")
print("BACKUP", backup)
print("SHA256", hashlib.sha256(p.read_bytes()).hexdigest())
print("AST_PARSE_PASS")
PY
