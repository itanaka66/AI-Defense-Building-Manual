# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 229 — Chapter 1: Creating and Placing the Public Key
# Run on: VM 230
# Script 2 of chapter 1 in this part

python3 -c 'from cryptography.hazmat.primitives import serialization; from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey; import hashlib; p="/etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem"; k=serialization.load_pem_private_key(open(p,"rb").read(),password=None); assert isinstance(k,Ed25519PrivateKey); b=k.public_key().public_bytes(serialization.Encoding.Raw,serialization.PublicFormat.Raw); print("public_key_sha256="+hashlib.sha256(b).hexdigest()); print("public_key_base64="+__import__("base64").b64encode(b).decode())'
