# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 230 — Chapter 4: Checking with the Production Key Pair
# Run on: VM 230
# Script 1 of chapter 4 in this part

sudo -u ai-defense /opt/ai-defense-manager/venv/bin/python3 -c 'from pathlib import Path; from cryptography.hazmat.primitives import serialization; from app.services.firewall_authorization_transport import _load_authorization_public_key; key=serialization.load_pem_private_key(Path("/etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem").read_bytes(),password=None); payload=b"AI-DEFENSE-AUTHORIZATION-KEY-PAIR-CHECK-v1"; signature=key.sign(b"FWAUTH1\n"+payload); _load_authorization_public_key().verify(signature,b"FWAUTH1\n"+payload); print("PRODUCTION_ED25519_KEY_PAIR=PASS")'
