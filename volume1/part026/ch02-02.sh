# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 26 — Chapter 2: Checking Whether the Document Exists
# Section: 2.1 The Administrator Certificate
# Run on: security-core VM 220 (root)
# Script 2 of chapter 2 in this part

openssl x509 -in /etc/wazuh-indexer/certs/admin.pem -noout -subject -issuer -dates -ext extendedKeyUsage
