# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 188 — Chapter 1: Evidence Key Settings
# Section: 1.2 Confirming That They Load
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && venv/bin/python -c 'from app.core.config import settings; p=settings.firewall_evidence_public_key_file; assert p == "/etc/ai-defense-manager/credentials/firewall-evidence-ed25519.pub"; print("firewall_evidence_public_key_file=PASS:", p)'
