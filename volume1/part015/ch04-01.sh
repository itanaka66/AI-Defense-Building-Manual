# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 4: Carrying the CA Certificate and Token
# Section: 4.1 Placing Them in the Transfer Location
# Run on: VM 220
# Script 1 of chapter 4 in this part

install -o ai-defense-transfer -g ai-defense-transfer -m 644 /etc/ai-defense-relay/ca.crt /srv/ai-defense-transfer/incoming/relay-ca.crt && install -o ai-defense-transfer -g ai-defense-transfer -m 600 /etc/ai-defense-relay/api.token /srv/ai-defense-transfer/incoming/relay-api.token && stat -c '%A %U:%G %s bytes %n' /srv/ai-defense-transfer/incoming/relay-ca.crt /srv/ai-defense-transfer/incoming/relay-api.token
