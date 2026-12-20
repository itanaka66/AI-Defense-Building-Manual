# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 221 — Chapter 4: Loading the Private Key Safely
# Run on: LXC401
# Script 1 of chapter 4 in this part

python3 -c 'from cryptography.hazmat.primitives import serialization; from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey; print("PEM loader:", callable(serialization.load_pem_private_key)); print("Ed25519:", callable(Ed25519PrivateKey.from_private_bytes))'
