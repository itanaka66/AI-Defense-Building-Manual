# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 1: Certificates and the Token
# Section: 1.3 The Server Certificate
# Run on: security-core VM 220 (root)
# Script 5 of chapter 1 in this part

openssl req -new -newkey rsa:2048 -nodes -keyout /etc/ai-defense-relay/server.key -out /etc/ai-defense-relay/server.csr -subj "/CN=192.168.0.220" -addext "subjectAltName=IP:192.168.0.220" && chmod 600 /etc/ai-defense-relay/server.key /etc/ai-defense-relay/server.csr
