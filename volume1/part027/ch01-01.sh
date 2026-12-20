# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 1: Has the Destination Been Created?
# Section: 1.1 The Startup Log
# Run on: security-core VM 220 (root)
# Script 1 of chapter 1 in this part

journalctl -u wazuh-indexer -b --no-pager | grep -Ei 'audit|sink|message routing|default storage' | tail -n 60
