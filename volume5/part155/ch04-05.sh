# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 4: Putting the Public Key on LXC401
# Section: 4.3 Signing on VM 230 and Verifying on LXC401
# Run on: VM 230
# Script 5 of chapter 4 in this part

sudo -u ai-defense python3 -c 'import base64; from cryptography.hazmat.primitives import serialization; p="/etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem"; k=serialization.load_pem_private_key(open(p,"rb").read(),password=None); m=b"firewall-executor-cross-host-test-v1"; print("message:",base64.b64encode(m).decode()); print("signature:",base64.b64encode(k.sign(m)).decode())'
