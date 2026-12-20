# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 257 — Chapter 2: Confirming the Keys Match
# Run on: VM 230
# Script 2 of chapter 2 in this part

openssl pkey -pubin -in /etc/ai-defense-manager/credentials/firewall-evidence-ed25519.pub -outform DER 2>/dev/null | sha256sum
