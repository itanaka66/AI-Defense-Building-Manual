# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 25 — Chapter 4: Setting It and Restarting
# Section: 4.3 Adding Two Lines
# Run on: security-core VM 220 (root)
# Script 4 of chapter 4 in this part

grep -nE '^[[:space:]]*plugins\.security\.audit\.(type|config\.log_request_body):' /etc/wazuh-indexer/opensearch.yml
