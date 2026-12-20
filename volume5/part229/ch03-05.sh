# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 229 — Chapter 3: Fixing the Tests
# Run on: VM 230
# Script 5 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/opt/ai-defense-manager/app/services/firewall_authorization_transport.py")
text = path.read_text()
old = r'b"FWAUTH1\\n"'
new = r'b"FWAUTH1\n"'

if text.count(old) != 1:
    raise SystemExit("Change aborted: target string is not unique")

path.write_text(text.replace(old, new, 1))
print("signature domain: corrected to a single newline escape")
PY
