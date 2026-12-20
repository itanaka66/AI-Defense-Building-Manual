# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 4: Putting the Public Key on LXC401
# Section: 4.2 Writing the Public Key
# Run on: LXC401
# Script 4 of chapter 4 in this part

stat -c '%A %a %U:%G %n' /etc/firewall-executor /etc/firewall-executor/authorization-ed25519.pub && python3 -c 'import hashlib; from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey; p="/etc/firewall-executor/authorization-ed25519.pub"; b=open(p,"rb").read(); assert len(b)==32; Ed25519PublicKey.from_public_bytes(b); print("public_key_sha256:",hashlib.sha256(b).hexdigest())'
