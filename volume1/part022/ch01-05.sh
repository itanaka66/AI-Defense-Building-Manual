# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 1: The VM 230 Side
# Section: 1.4 Checking TLS
# Run on: VM 230
# Script 5 of chapter 1 in this part

openssl x509 -in /etc/ai-defense-manager/credentials/relay-ca.crt -noout -subject -issuer -dates -fingerprint -sha256
