# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 3: Secrets Passed by systemd
# Section: 3.2 Placing the Files
# Run on: security-core VM 220 (root)
# Script 7 of chapter 3 in this part

install -o root -g root -m 600 /etc/ai-defense-relay/ca.crt /etc/credstore/ai-defense-relay-ca && echo "RELAY_CA_CREDENTIAL_PREPARED"
