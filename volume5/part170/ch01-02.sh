# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 1: Validating the lookup Response
# Section: 1.2 The Validation Function
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_authorization_transport.py")
s = p.read_text()

anchor = "\ndef _send_record(record: dict) -> str:\n"
assert s.count(anchor) == 1
assert "def _verify_lookup_response(" not in s

block = '''

def _verify_lookup_response(
    stdout: bytes,
    *,
    operation_id: str,
    request_digest: str,
    authorization_jti: str,
) -> str:
    if not isinstance(stdout, bytes) or not 1 <= len(stdout) <= MAX_RESPONSE_BYTES:
        raise FirewallAuthorizationTransportError(
            "Lookup response size is invalid"
        )

    try:
        response = json.loads(
            stdout.decode("utf-8"),
            object_pairs_hook=_reject_duplicate_keys,
            parse_constant=lambda value: (_ for _ in ()).throw(
                ValueError("Invalid JSON constant")
            ),
        )
    except (UnicodeDecodeError, json.JSONDecodeError, ValueError) as exc:
        raise FirewallAuthorizationTransportError(
            "Lookup response is not valid strict JSON"
        ) from exc

    expected_keys = {
        "ok",
        "action",
        "operation_id",
        "status",
        "expires_at",
        "request_digest",
        "authorization_jti",
        "mutated",
    }
    if not isinstance(response, dict) or set(response) != expected_keys:
        raise FirewallAuthorizationTransportError(
            "Lookup response fields are invalid"
        )

    if (
        response["ok"] is not True
        or response["action"] != "lookup"
        or response["operation_id"] != operation_id
        or response["status"] != "authorized"
        or type(response["expires_at"]) is not int
        or response["expires_at"] <= 0
        or response["request_digest"] != request_digest
        or response["authorization_jti"] != authorization_jti
        or not isinstance(response["authorization_jti"], str)
        or not response["authorization_jti"]
        or response["mutated"] is not False
    ):
        raise FirewallAuthorizationTransportError(
            "Lookup response verification failed"
        )

    return json.dumps(
        response,
        sort_keys=True,
        separators=(",", ":"),
        ensure_ascii=False,
        allow_nan=False,
    )
'''

s = s.replace(anchor, block + anchor, 1)
compile(s, str(p), "exec")
p.write_text(s)
print("UPDATED: strict read-only lookup response verifier added")
PY
