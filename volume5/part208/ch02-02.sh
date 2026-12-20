# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 208 — Chapter 2: Checking with Real Signatures
# Section: 2.1 Correspondence Between the Signing Key and the Verification Public Key
# Run on: VM 230
# Script 2 of chapter 2 in this part

sudo openssl pkey -in /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem -pubout -outform DER 2>/dev/null | tail -c 32 | sha256sum
