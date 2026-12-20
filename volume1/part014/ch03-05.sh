# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 3: Secrets Passed by systemd
# Section: 3.2 Placing the Files
# Run on: security-core VM 220 (root)
# Script 5 of chapter 3 in this part

install -o root -g root -m 600 /etc/ai-defense-relay/server.crt /etc/credstore/ai-defense-relay-server-cert && install -o root -g root -m 600 /etc/wazuh-indexer/certs/root-ca.pem /etc/credstore/ai-defense-indexer-ca && echo "TLS_CERTIFICATE_CREDENTIALS_PREPARED"
