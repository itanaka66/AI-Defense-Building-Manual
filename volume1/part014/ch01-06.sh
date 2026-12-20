# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 1: Certificates and the Token
# Section: 1.3 The Server Certificate
# Run on: security-core VM 220 (root)
# Script 6 of chapter 1 in this part

printf '%s\n' 'subjectAltName=IP:192.168.0.220' 'extendedKeyUsage=serverAuth' 'keyUsage=critical,digitalSignature,keyEncipherment' 'basicConstraints=critical,CA:FALSE' > /etc/ai-defense-relay/server.ext && openssl x509 -req -in /etc/ai-defense-relay/server.csr -CA /etc/ai-defense-relay/ca.crt -CAkey /etc/ai-defense-relay/ca.key -CAcreateserial -out /etc/ai-defense-relay/server.crt -days 825 -sha256 -extfile /etc/ai-defense-relay/server.ext && chmod 644 /etc/ai-defense-relay/server.crt /etc/ai-defense-relay/server.ext
