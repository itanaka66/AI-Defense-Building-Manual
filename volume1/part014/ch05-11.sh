# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 5: The systemd Service
# Section: 5.2 Checks Before Starting
# Run on: security-core VM 220 (root)
# Script 11 of chapter 5 in this part

grep -nE 'CREDENTIALS_DIRECTORY|credential\(|indexer-ca|server-cert|server-key|relay-token|indexer-password' /opt/ai-defense-relay/relay.py
