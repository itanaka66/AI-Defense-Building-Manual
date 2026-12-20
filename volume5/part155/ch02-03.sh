# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 2: The Signing Library
# Section: 2.1 Installing It on LXC401
# Run on: LXC401
# Script 3 of chapter 2 in this part

python3 -c 'from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey; from cryptography.exceptions import InvalidSignature; k=Ed25519PrivateKey.generate(); p=k.public_key(); m=b"firewall-executor-test"; s=k.sign(m); p.verify(s,m); print("valid_signature: ACCEPTED"); exec("""try:\n p.verify(s,bytes([0]))\n print("tampered_signature: UNEXPECTED_ACCEPT")\nexcept InvalidSignature:\n print("tampered_signature: REJECTED")""")'
