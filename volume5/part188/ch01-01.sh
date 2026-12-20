# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 188 — Chapter 1: Evidence Key Settings
# Section: 1.1 Adding the Settings
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path

p = Path("app/core/config.py")
s = p.read_text()
old = "    firewall_authorization_private_key_file: str = \"/etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem\"\n"
new = old + "    firewall_verification_private_key_file: str = \"/etc/ai-defense-manager/credentials/firewall-verification-ed25519.pem\"\n"
assert s.count(old) == 1, "expected setting line not found uniquely"
p.write_text(s.replace(old, new, 1))
'
