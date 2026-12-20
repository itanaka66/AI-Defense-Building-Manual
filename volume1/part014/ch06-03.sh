# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 6: Starting and Checking Connections
# Section: 6.2 Checking TLS
# Run on: security-core VM 220 (root)
# Script 3 of chapter 6 in this part

timeout 5 openssl s_client -connect 192.168.0.220:8765 -CAfile /etc/ai-defense-relay/ca.crt -verify_ip 192.168.0.220 -verify_return_error -brief </dev/null
