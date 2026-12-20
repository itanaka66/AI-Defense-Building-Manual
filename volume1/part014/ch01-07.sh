# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 1: Certificates and the Token
# Section: 1.3 The Server Certificate
# Run on: security-core VM 220 (root)
# Script 7 of chapter 1 in this part

openssl verify -CAfile /etc/ai-defense-relay/ca.crt -verify_ip 192.168.0.220 -purpose sslserver /etc/ai-defense-relay/server.crt && test "$(openssl x509 -in /etc/ai-defense-relay/server.crt -pubkey -noout | openssl sha256)" = "$(openssl pkey -in /etc/ai-defense-relay/server.key -pubout | openssl sha256)" && echo "CERTIFICATE_AND_PRIVATE_KEY_VALID"
