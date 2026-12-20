# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 1: Certificates and the Token
# Section: 1.2 The Internal CA
# Run on: security-core VM 220 (root)
# Script 4 of chapter 1 in this part

openssl req -x509 -newkey rsa:3072 -sha256 -days 3650 -nodes -keyout /etc/ai-defense-relay/ca.key -out /etc/ai-defense-relay/ca.crt -subj "/CN=AI-Defense-Relay-Internal-CA" -addext "basicConstraints=critical,CA:TRUE" -addext "keyUsage=critical,keyCertSign,cRLSign" && chmod 600 /etc/ai-defense-relay/ca.key && chmod 644 /etc/ai-defense-relay/ca.crt
