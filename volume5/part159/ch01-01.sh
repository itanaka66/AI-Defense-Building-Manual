# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 1: Preparing for Signing
# Section: 1.1 Checking the Key Pair
# Run on: VM 230
# Script 1 of chapter 1 in this part

openssl pkey -in /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem -pubout -outform DER | tail -c 32 | od -An -tx1
