# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 26 — Chapter 1: Where the Settings Are Read From
# Section: 1.1 Node Settings and the File
# Run on: security-core VM 220 (root)
# Script 2 of chapter 1 in this part

grep -nE '^[[:space:]]*plugins\.security\.audit\.(type|config\.log_request_body):' /etc/wazuh-indexer/opensearch.yml && stat -c '%U:%G %a %s' /etc/wazuh-indexer/opensearch.yml
