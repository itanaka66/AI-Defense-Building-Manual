# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 1: Preparing for Signing
# Section: 1.3 Adding the Private Key Location to the Settings
# Run on: VM 230
# Script 8 of chapter 1 in this part

python3 -c 'from pathlib import Path; p=Path("/opt/ai-defense-manager/app/core/config.py"); s=p.read_text(); line="    firewall_authorization_private_key_file: str = \"/etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem\"\n"; assert s.count(line)==2, f"unexpected count: {s.count(line)}"; p.write_text(s.replace(line, "", 1))'
