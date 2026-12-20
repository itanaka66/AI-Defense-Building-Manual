# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 3: Looking for Where the Audit Log Is Saved
# Section: 3.3 Log Files
# Run on: security-core VM 220 (root)
# Script 3 of chapter 3 in this part

grep -nEi 'audit|compliance|logger|appender|fileName|filePattern' /etc/wazuh-indexer/log4j2.properties
