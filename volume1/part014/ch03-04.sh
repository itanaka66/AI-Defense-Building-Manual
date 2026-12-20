# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 3: Secrets Passed by systemd
# Section: 3.2 Placing the Files
# Run on: security-core VM 220 (root)
# Script 4 of chapter 3 in this part

stat -c '%A %a %U:%G %s bytes %n' /etc/credstore/ai-defense-indexer-password /etc/credstore/ai-defense-relay-token /etc/credstore/ai-defense-relay-server-key
