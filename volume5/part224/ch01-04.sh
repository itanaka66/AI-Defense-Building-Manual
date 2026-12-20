# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 224 — Chapter 1: Placing the Public Key
# Run on: VM 230
# Script 4 of chapter 1 in this part

openssl pkey -pubin -in /etc/ai-defense-manager/credentials/firewall-evidence-ed25519.pub -outform DER | sha256sum
