# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 210 — Chapter 3: Fixing the Gate
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path
import ast

path = Path("app/services/execution_gateway.py")
source = path.read_text()

if "import json\n" not in source:
    source = source.replace("import sqlite3\n", "import json\nimport sqlite3\n", 1)

marker = "\ndef _require_valid_firewall_claim(\n"
helper = '''
def _reject_duplicate_authorization_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("Duplicate JSON key")
        result[key] = value
    return result


def _reject_authorization_json_constant(value):
    raise ValueError("Invalid JSON constant")


def _validate_authorization_response(
    response_json: str,
    operation_id: str,
    request_digest: str,
    now: int,
) -> int:
    try:
        if not isinstance(response_json, str) or not response_json:
            raise ValueError("Missing authorization response")
        response = json.loads(
            response_json,
            object_pairs_hook=_reject_duplicate_authorization_keys,
            parse_constant=_reject_authorization_json_constant,
        )
        expected_keys = {
            "ok", "action", "operation_id", "status",
            "expires_at", "request_digest", "mutated",
        }
        if not isinstance(response, dict) or set(response) != expected_keys:
            raise ValueError("Invalid authorization response fields")
        expires_at = response["expires_at"]
        if (
            response["ok"] is not True
            or response["action"] != "authorize"
            or response["operation_id"] != operation_id
            or response["status"] != "authorized"
            or type(expires_at) is not int
            or expires_at <= now
            or response["request_digest"] != request_digest
            or response["mutated"] is not False
        ):
            raise ValueError("Authorization response is inconsistent")
        return expires_at
    except (ValueError, TypeError, UnicodeError, RecursionError) as exc:
        raise ExecutionIntegrityError(
            "Firewall authorization response is missing or invalid"
        ) from exc

'''
if source.count(marker) != 1:
    raise SystemExit("Claim Gate insertion target mismatch")
if "_validate_authorization_response(" in source:
    raise SystemExit("Authorization response validator already exists")
source = source.replace(marker, "\n" + helper + marker, 1)

old_select = '''                a.operation_id, a.execution_id, a.request_digest,
                a.status AS authorization_status,
'''
new_select = '''                a.operation_id, a.execution_id, a.request_digest,
                a.response_json,
                a.status AS authorization_status,
'''
if source.count(old_select) != 1:
    raise SystemExit("Authorization SELECT replacement target mismatch")
source = source.replace(old_select, new_select, 1)

old_digest_check = '''    if (
        row["operation_id"] != execution_id
        or row["execution_id"] != execution_id
        or row["authorization_status"] != "registered"
        or not isinstance(digest, str)
        or len(digest) != 64
        or any(char not in "0123456789abcdef" for char in digest)
    ):
        raise ExecutionIntegrityError(
            "Firewall authorization record is missing or inconsistent"
        )

    claim_id = row["claim_id"]
'''
new_digest_check = '''    if (
        row["operation_id"] != execution_id
        or row["execution_id"] != execution_id
        or row["authorization_status"] != "registered"
        or not isinstance(digest, str)
        or len(digest) != 64
        or any(char not in "0123456789abcdef" for char in digest)
    ):
        raise ExecutionIntegrityError(
            "Firewall authorization record is missing or inconsistent"
        )

    now = int(datetime.now(timezone.utc).timestamp())
    authorization_expires_at = _validate_authorization_response(
        row["response_json"],
        execution_id,
        digest,
        now,
    )

    claim_id = row["claim_id"]
'''
if source.count(old_digest_check) != 1:
    raise SystemExit("Authorization validation insertion target mismatch")
source = source.replace(old_digest_check, new_digest_check, 1)

old_lease_check = '''        or claimed_at <= 0
        or lease_expires_at - claimed_at != 30
    ):
'''
new_lease_check = '''        or claimed_at <= 0
        or lease_expires_at - claimed_at != 30
        or claimed_at >= authorization_expires_at
        or lease_expires_at > authorization_expires_at
    ):
'''
if source.count(old_lease_check) != 1:
    raise SystemExit("Claim lease validation target mismatch")
source = source.replace(old_lease_check, new_lease_check, 1)

old_now = '''    now = int(datetime.now(timezone.utc).timestamp())
    if not claimed_at <= now < lease_expires_at:
'''
new_now = '''    if not claimed_at <= now < lease_expires_at:
'''
if source.count(old_now) != 1:
    raise SystemExit("Duplicate clock-read replacement target mismatch")
source = source.replace(old_now, new_now, 1)

ast.parse(source)
path.write_text(source)
print("execution_gateway.py updated; AST validation passed")
PY
