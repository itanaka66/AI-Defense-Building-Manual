# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 2: The Query Process
# Section: 2.2 Calling lookup over SSH
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_authorization_transport.py")
s = p.read_text()

anchor = "\ndef send_pending_authorizations(*, limit: int = 10) -> dict:\n"
assert s.count(anchor) == 1
assert "def _lookup_record(" not in s

block = '''

def _lookup_record(record: dict) -> str:
    operation_id = record.get("operation_id")
    request_digest = record.get("request_digest")
    stored_jti = record.get("jti")
    token = record.get("token")

    if (
        not isinstance(operation_id, str)
        or not isinstance(request_digest, str)
        or not isinstance(stored_jti, str)
        or not isinstance(token, str)
        or not token
    ):
        raise FirewallAuthorizationTransportError(
            "Stored unknown authorization record is invalid"
        )

    token_jti = _token_jti(token)
    if token_jti != stored_jti:
        raise FirewallAuthorizationTransportError(
            "Stored authorization JTI does not match token"
        )

    request = json.dumps(
        {
            "action": "lookup",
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
        raise FirewallAuthorizationTransportError(
            "Read-only lookup SSH request timed out"
        ) from exc
    except OSError as exc:
        raise FirewallAuthorizationTransportError(
            "Read-only lookup SSH transport could not start"
        ) from exc

    if completed.returncode != 0:
        raise FirewallAuthorizationTransportError(
            "Read-only lookup SSH request failed"
        )

    return _verify_lookup_response(
        completed.stdout,
        operation_id=operation_id,
        request_digest=request_digest,
        authorization_jti=stored_jti,
    )
'''

s = s.replace(anchor, block + anchor, 1)
compile(s, str(p), "exec")
p.write_text(s)
print("UPDATED: read-only lookup SSH transport added")
PY
