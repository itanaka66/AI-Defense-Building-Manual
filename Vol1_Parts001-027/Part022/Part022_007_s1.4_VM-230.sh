openssl s_client -connect 192.168.0.220:8765 -CAfile /etc/ai-defense-manager/credentials/relay-ca.crt -showcerts </dev/null 2>/dev/null | openssl x509 -noout -subject -ext subjectAltName
