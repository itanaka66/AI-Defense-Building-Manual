# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 257 — Chapter 3: VM 230 Settings
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && printf '%s\n' '--- KEY FILE METADATA ---' && stat -c '%a %U:%G %s bytes %n' /etc/ai-defense-manager/credentials/firewall-evidence-ed25519.pub && printf '%s\n' '--- VERIFIER PERMISSION RULES ---' && sed -n '73,112p' app/services/firewall_inspect_evidence.py && printf '%s\n' '--- RUNTIME CONFIGURED PATH ---' && ./venv/bin/python -c 'from app.core.config import settings; print(settings.firewall_evidence_public_key_file)' 2>&1
