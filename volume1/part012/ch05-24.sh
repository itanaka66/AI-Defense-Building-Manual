# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.6 The Indexer's Security Settings
# Run on: security-core VM 220 (root)
# Script 24 of chapter 5 in this part

grep -nE '^[[:space:]]*(plugins\.security\.ssl\.http\.clientauth_mode|plugins\.security\.authcz\.admin_dn|plugins\.security\.ssl\.transport\.enforce_hostname_verification)[[:space:]]*:' /etc/wazuh-indexer/opensearch.yml
