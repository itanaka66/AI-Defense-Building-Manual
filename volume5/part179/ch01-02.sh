# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 179 — Chapter 1: States in the Lookup Response
# Section: 1.2 Fixing
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_authorization_transport.py")
s = p.read_text()
start = s.index("def _verify_lookup_response(")
end = s.find("\ndef ", start + 1)
if end < 0:
    end = len(s)

section = s[start:end]
old = 'response["status"] != "authorized"'
new = (
    'not isinstance(response["status"], str) '
    'or response["status"] not in ("authorized", "expired")'
)

if section.count(old) != 1:
    raise SystemExit("Expected status check not found exactly once; no change made")

p.write_text(s[:start] + section.replace(old, new, 1) + s[end:])
print("PATCHED: lookup accepts only string statuses authorized/expired")
PY
