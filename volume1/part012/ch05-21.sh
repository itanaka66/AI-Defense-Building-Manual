# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.5 Wazuh Indexer
# Run on: security-core VM 220 (root)
# Script 21 of chapter 5 in this part

openssl x509 -in /etc/wazuh-indexer/certs/wazuh-indexer.pem -noout -subject -issuer -dates -ext subjectAltName
