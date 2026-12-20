# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 26 — Chapter 1: Where the Settings Are Read From
# Section: 1.3 ConfigurationRepository
# Run on: security-core VM 220 (root)
# Script 13 of chapter 1 in this part

journalctl -u wazuh-indexer --since "2026-11-21 08:20:00" --no-pager | grep -Ei 'Hot-reloading of audit configuration|Audit configuration settings found|Using configuration with defaults from opensearch settings'
