# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 5: Checking That the SOC Platform Is Running
# Section: 5.3 Wazuh API Response and Certificate
# Run on: security-core VM 220 (root)
# Script 5 of chapter 5 in this part

echo | openssl s_client \
  -connect 127.0.0.1:55000 \
  -servername localhost 2>/dev/null \
  | openssl x509 -noout \
      -subject -issuer -dates -fingerprint -sha256
