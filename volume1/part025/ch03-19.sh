# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 25 — Chapter 3: What Is Recorded
# Section: 3.5 The Names of the Setting Keys
# Run on: security-core VM 220 (root)
# Script 19 of chapter 3 in this part

grep -nEi '^[[:space:]]*plugins\.security\.audit\.|^[[:space:]]*opendistro_security\.audit\.' /etc/wazuh-indexer/opensearch.yml
