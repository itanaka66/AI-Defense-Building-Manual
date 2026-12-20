# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 1: Investigation
# Section: 1.2 The Names of the Alert Indices
# Run on: security-core VM 220 (root)
# Script 2 of chapter 1 in this part

grep -nE '"index_patterns"|"index_pattern"|"index"' /etc/filebeat/wazuh-template.json
