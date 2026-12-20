# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 240 — Chapter 1: Copying the Signing Module
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey; print("ED25519_IMPORT_PASS")'
