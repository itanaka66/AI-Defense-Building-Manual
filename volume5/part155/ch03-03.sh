# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 3: Creating the Signing Key
# Section: 3.1 Creating the Private Key on VM 230
# Run on: VM 230
# Script 3 of chapter 3 in this part

stat -c '%A %a %U:%G %n' /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem && sudo -u ai-defense python3 -c 'import base64,hashlib; from cryptography.hazmat.primitives import serialization; p="/etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem"; k=serialization.load_pem_private_key(open(p,"rb").read(),password=None); raw=k.public_key().public_bytes(serialization.Encoding.Raw,serialization.PublicFormat.Raw); print("public_key_base64:",base64.b64encode(raw).decode()); print("public_key_sha256:",hashlib.sha256(raw).hexdigest())'
