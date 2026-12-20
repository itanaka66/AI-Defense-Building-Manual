# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 2: Preparing the Definition Files
# Section: 2.7 Checking the Administrator Certificate
# Run on: security-core VM 220 (root)
# Script 14 of chapter 2 in this part

openssl x509 -in /etc/wazuh-indexer/certs/admin.pem -noout -subject -nameopt RFC2253
