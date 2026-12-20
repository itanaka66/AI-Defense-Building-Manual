# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 257 — Chapter 2: Confirming the Keys Match
# Run on: VM 230
# Script 3 of chapter 2 in this part

printf '%s\n' '--- OPENSSL VERSION ---' && openssl version && printf '%s\n' '--- PUBLIC KEY PARSE ---' && openssl pkey -pubin -in /etc/ai-defense-manager/credentials/firewall-evidence-ed25519.pub -text_pub -noout && printf '%s\n' '--- DER SHA256 ---' && openssl pkey -pubin -in /etc/ai-defense-manager/credentials/firewall-evidence-ed25519.pub -outform DER 2>&1 | sha256sum
