# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.6 The Indexer's Security Settings
# Run on: security-core VM 220 (root)
# Script 26 of chapter 5 in this part

journalctl -u wazuh-indexer -n 100 --no-pager | grep -Ei 'security plugin|initialized|authentication|backend role|internal user database' | tail -20
