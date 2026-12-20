# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 2: The Signing Library
# Section: 2.2 VM 230
# Run on: VM 230
# Script 4 of chapter 2 in this part

sudo -u ai-defense python3 -c 'import cryptography; print("cryptography:",cryptography.__version__); from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey; print("Ed25519: AVAILABLE")'
