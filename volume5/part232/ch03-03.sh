# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 232 — Chapter 3: Invalid Strings in the Sending Process
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_authorization_transport.py")
s = p.read_text()

helper = '''def _encode_stored_token(token: str) -> bytes:
    try:
        return token.encode("utf-8")
    except UnicodeEncodeError as exc:
        raise FirewallAuthorizationTransportError(
            "Stored authorization token encoding is invalid"
        ) from exc


'''

if "def _encode_stored_token(" in s:
    raise SystemExit("Helper already exists")

names = ("_token_expiry", "_token_block_expiry", "_token_jti", "_send_record")

for name in names:
    start_marker = f"def {name}("
    start = s.find(start_marker)
    if start < 0:
        raise SystemExit(f"Missing function: {name}")
    next_def = s.find("\ndef ", start + len(start_marker))
    end = len(s) if next_def < 0 else next_def
    section = s[start:end]
    old = 'len(token.encode("utf-8"))'
    if section.count(old) != 1:
        raise SystemExit(f"Unexpected encode count in {name}")
    s = s[:start] + section.replace(old, 'len(_encode_stored_token(token))', 1) + s[end:]

insert_at = s.find("def _token_expiry(")
if insert_at < 0:
    raise SystemExit("Token expiry function missing")
s = s[:insert_at] + helper + s[insert_at:]

p.write_text(s)
print("AUTHORIZATION_TRANSPORT_UTF8_SOURCE_FIXED")
PY
