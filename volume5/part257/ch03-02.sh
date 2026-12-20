# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 257 — Chapter 3: VM 230 Settings
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python -c 'from app.services.firewall_inspect_evidence import _load_public_key; from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey; key=_load_public_key(); print("PRODUCTION_PUBLIC_KEY_LOAD_PASS" if isinstance(key, Ed25519PublicKey) else "PUBLIC_KEY_TYPE_FAIL")'
