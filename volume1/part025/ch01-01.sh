# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 25 — Chapter 1: Checking the Configuration File
# Run on: security-core VM 220 (root)
# Script 1 of chapter 1 in this part

stat -c '%n | owner=%U:%G | mode=%a | size=%s bytes | modified=%y' /etc/wazuh-indexer/opensearch.yml
