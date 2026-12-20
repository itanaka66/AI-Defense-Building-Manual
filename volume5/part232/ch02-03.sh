# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 232 — Chapter 2: Invalid Strings in the Authorization Queue
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_authorization_outbox.py")
s = p.read_text()

old_token = '''    if not isinstance(token, str) or not token or len(token.encode("utf-8")) > 4096:
        raise AuthorizationOutboxError("Invalid authorization token")
'''
new_token = '''    if not isinstance(token, str) or not token:
        raise AuthorizationOutboxError("Invalid authorization token")
    try:
        token_bytes = token.encode("utf-8")
    except UnicodeEncodeError as exc:
        raise AuthorizationOutboxError("Invalid authorization token encoding") from exc
    if len(token_bytes) > 4096:
        raise AuthorizationOutboxError("Invalid authorization token")
'''

old_response = '''    if (
        not isinstance(response_json, str)
        or not response_json
        or len(response_json.encode("utf-8")) > 4096
    ):
        raise AuthorizationOutboxError("Invalid registration response")
'''
new_response = '''    if not isinstance(response_json, str) or not response_json:
        raise AuthorizationOutboxError("Invalid registration response")
    try:
        response_bytes = response_json.encode("utf-8")
    except UnicodeEncodeError as exc:
        raise AuthorizationOutboxError("Invalid registration response encoding") from exc
    if len(response_bytes) > 4096:
        raise AuthorizationOutboxError("Invalid registration response")
'''

if s.count(old_token) != 1:
    raise SystemExit("Token validation block mismatch; no changes written")
if s.count(old_response) != 1:
    raise SystemExit("Response validation block mismatch; no changes written")

s = s.replace(old_token, new_token, 1)
s = s.replace(old_response, new_response, 1)
p.write_text(s)
print("AUTHORIZATION_OUTBOX_UTF8_SOURCE_FIXED")
PY
