# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 2: Preparing the Definition Files
# Section: 2.7 Checking the Administrator Certificate
# Run on: security-core VM 220 (root)
# Script 15 of chapter 2 in this part

grep -nA5 -B2 'plugins.security.authcz.admin_dn' /etc/wazuh-indexer/opensearch.yml
