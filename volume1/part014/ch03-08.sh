# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 3: Secrets Passed by systemd
# Section: 3.2 Placing the Files
# Run on: security-core VM 220 (root)
# Script 8 of chapter 3 in this part

openssl verify -CAfile /etc/credstore/ai-defense-relay-ca -verify_ip 192.168.0.220 -purpose sslserver /etc/credstore/ai-defense-relay-server-cert && test "$(openssl x509 -in /etc/credstore/ai-defense-relay-server-cert -pubkey -noout | openssl sha256)" = "$(openssl pkey -in /etc/credstore/ai-defense-relay-server-key -pubout | openssl sha256)" && echo "RELAY_TLS_CREDENTIALS_VALID"
