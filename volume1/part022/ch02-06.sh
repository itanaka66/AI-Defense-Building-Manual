# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 2: The Relay Side
# Section: 2.5 Permissions of the Secrets
# Run on: VM 220
# Script 6 of chapter 2 in this part

stat -c '%A %a %U:%G %n' /etc/credstore /etc/credstore/ai-defense-relay-token /etc/credstore/ai-defense-indexer-password /etc/credstore/ai-defense-indexer-ca /etc/credstore/ai-defense-relay-server-cert /etc/credstore/ai-defense-relay-server-key
