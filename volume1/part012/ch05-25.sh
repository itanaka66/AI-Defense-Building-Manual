# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.6 The Indexer's Security Settings
# Run on: security-core VM 220 (root)
# Script 25 of chapter 5 in this part

grep -nE '^[[:space:]]*plugins\.security\.(authcz\.rest\.impersonation|allow_default_init_securityindex|audit\.type|disabled|allow_unsafe_democertificates)[[:space:]]*:' /etc/wazuh-indexer/opensearch.yml
