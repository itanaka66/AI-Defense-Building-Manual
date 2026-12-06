openssl s_client -connect 192.168.0.220:8765 -CAfile /etc/ai-defense-manager/credentials/relay-ca.crt -verify_return_error -brief </dev/null
