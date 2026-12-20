# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 1: Audit Log Settings
# Section: 1.2 audit.yml
# Run on: security-core VM 220 (root)
# Script 4 of chapter 1 in this part

grep -nEi 'audit|appender|fileName|filePattern' /etc/wazuh-indexer/log4j2.properties
