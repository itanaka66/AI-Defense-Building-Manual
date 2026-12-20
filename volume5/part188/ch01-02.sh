# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 188 — Chapter 1: Evidence Key Settings
# Section: 1.1 Adding the Settings
# Run on: VM 230
# Script 2 of chapter 1 in this part

python3 -c '
from pathlib import Path
p = Path("/opt/ai-defense-manager/app/core/config.py")
s = p.read_text()
old = "    firewall_verification_private_key_file: str = \"/etc/ai-defense-manager/credentials/firewall-verification-ed25519.pem\"\n"
new = old + "    firewall_evidence_public_key_file: str = \"/etc/ai-defense-manager/credentials/firewall-evidence-ed25519.pub\"\n"
if s.count(old) != 1:
    raise SystemExit("expected_config_line_not_unique")
if "firewall_evidence_public_key_file" in s:
    raise SystemExit("setting_already_exists")
p.write_text(s.replace(old, new))
print("config_setting_added")
'
