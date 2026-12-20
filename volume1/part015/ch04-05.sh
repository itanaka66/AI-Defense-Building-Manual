# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 4: Carrying the CA Certificate and Token
# Section: 4.3 Confirming That the CA Certificate Is the Same
# Run on: VM 220
# Script 5 of chapter 4 in this part

openssl x509 -in /etc/ai-defense-relay/ca.crt -noout -subject -fingerprint -sha256
