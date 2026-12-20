# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 3: Secrets Passed by systemd
# Section: 3.2 Placing the Files
# Run on: security-core VM 220 (root)
# Script 3 of chapter 3 in this part

install -o root -g root -m 600 /root/ai-defense-reader.password /etc/credstore/ai-defense-indexer-password && install -o root -g root -m 600 /etc/ai-defense-relay/api.token /etc/credstore/ai-defense-relay-token && install -o root -g root -m 600 /etc/ai-defense-relay/server.key /etc/credstore/ai-defense-relay-server-key && echo "SYSTEMD_CREDENTIAL_FILES_PREPARED"
