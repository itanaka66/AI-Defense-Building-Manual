timeout 5 openssl s_client -connect 192.168.0.220:8765 -CAfile /etc/ai-defense-relay/ca.crt -verify_ip 192.168.0.220 -verify_return_error -brief </dev/null
