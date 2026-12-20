# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 2: The Query Process
# Section: 2.1 Getting the Authorization ID from the Stored Authorization
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import re

p = Path("app/services/firewall_authorization_transport.py")
s = p.read_text()

anchor = "\ndef _verify_response(\n"
assert s.count(anchor) == 1
assert "def _token_jti(" not in s

block = '''

def _token_jti(token: str) -> str:
    if not isinstance(token, str) or not token or len(token.encode("utf-8")) > 4096:
        raise FirewallAuthorizationTransportError(
            "Stored authorization token is invalid"
        )
    try:
        envelope = json.loads(
            token,
            object_pairs_hook=_reject_duplicate_keys,
            parse_constant=lambda value: (_ for _ in ()).throw(
                ValueError("Invalid JSON constant")
            ),
        )
    except (json.JSONDecodeError, ValueError) as exc:
        raise FirewallAuthorizationTransportError(
            "Stored authorization token is not valid strict JSON"
        ) from exc

    if not isinstance(envelope, dict) or set(envelope) != {"payload", "signature"}:
        raise FirewallAuthorizationTransportError(
            "Stored authorization token envelope is invalid"
        )

    payload = envelope["payload"]
    if not isinstance(payload, dict):
        raise FirewallAuthorizationTransportError(
            "Stored authorization token payload is invalid"
        )

    jti = payload.get("jti")
    if not isinstance(jti, str) or re.fullmatch(r"[0-9a-f]{64}", jti) is None:
        raise FirewallAuthorizationTransportError(
            "Stored authorization token JTI is invalid"
        )
    return jti
'''

s = s.replace(anchor, block + anchor, 1)
s = s.replace("import json\\n", "import json\\nimport re\\n", 1)
compile(s, str(p), "exec")
p.write_text(s)
print("UPDATED: strict token JTI extractor added")
PY
