# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 229 — Chapter 2: Adding the Setting and the Verification
# Run on: VM 230
# Script 1 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/opt/ai-defense-manager/app/core/config.py")
text = path.read_text()
anchor = '    firewall_authorization_private_key_file: str = "/etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem"\n'
addition = '    firewall_authorization_public_key_file: str = "/etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pub"\n'

if text.count(anchor) != 1:
    raise SystemExit("Change aborted: insertion point is not unique")
if addition in text:
    raise SystemExit("Change aborted: the setting already exists")

path.write_text(text.replace(anchor, anchor + addition, 1))
print("config.py: authorization public key setting added")
PY
