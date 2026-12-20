# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 5: The systemd Service
# Section: 5.2 Checks Before Starting
# Run on: security-core VM 220 (root)
# Script 5 of chapter 5 in this part

stat -c '%a %U:%G %n' \
  /etc/credstore/ai-defense-relay-token \
  /etc/credstore/ai-defense-indexer-password \
  /etc/credstore/ai-defense-indexer-ca \
  /etc/credstore/ai-defense-relay-server-cert \
  /etc/credstore/ai-defense-relay-server-key
