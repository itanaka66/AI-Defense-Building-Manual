# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 179 — Chapter 1: States in the Lookup Response
# Section: 1.2 Fixing
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_authorization_transport.py")
s = p.read_text()
old = '''        or not isinstance(response["status"], str) or response["status"] not in ("authorized", "expired")
'''
new = '''        or not isinstance(response["status"], str)
        or response["status"] not in ("authorized", "expired")
'''
if s.count(old) != 1:
    raise SystemExit("Expected formatting target not found exactly once; no change made")
p.write_text(s.replace(old, new, 1))
print("FORMATTED: lookup status validation")
PY
