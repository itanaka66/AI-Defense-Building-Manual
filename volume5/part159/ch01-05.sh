# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 1: Preparing for Signing
# Section: 1.2 Installing cryptography in the Production Virtual Environment
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; from cryptography.hazmat.primitives import serialization; from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey; p=Path("/etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem"); k=serialization.load_pem_private_key(p.read_bytes(),password=None); assert isinstance(k,Ed25519PrivateKey); m=b"FWAUTH1\nsignature-self-test"; s=k.sign(m); k.public_key().verify(s,m); print("ED25519_SIGN_VERIFY_OK")'
