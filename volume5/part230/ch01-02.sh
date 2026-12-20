# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 230 — Chapter 1: Checking the Keys and Files
# Run on: VM 230
# Script 2 of chapter 1 in this part

python3 -c 'import base64,hashlib; from pathlib import Path; from cryptography.hazmat.primitives import serialization; from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey; d=Path("/etc/ai-defense-manager/credentials"); raw=base64.b64decode((d/"firewall-authorization-ed25519.pub").read_bytes().strip(),validate=True); key=serialization.load_pem_private_key((d/"firewall-authorization-ed25519.pem").read_bytes(),password=None); derived=key.public_key().public_bytes(serialization.Encoding.Raw,serialization.PublicFormat.Raw); print("public_file_sha256:",hashlib.sha256(raw).hexdigest()); print("derived_public_sha256:",hashlib.sha256(derived).hexdigest()); print("key_match:",raw==derived)'
