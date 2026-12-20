# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 1: The VM 230 Side
# Section: 1.4 Checking TLS
# Run on: VM 230
# Script 7 of chapter 1 in this part

openssl s_client -connect 192.168.0.220:8765 -CAfile /etc/ai-defense-manager/credentials/relay-ca.crt -showcerts </dev/null 2>/dev/null | openssl x509 -noout -subject -ext subjectAltName
