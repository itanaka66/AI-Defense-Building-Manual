# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 1: Audit Log Settings
# Section: 1.3 The Indexer's Operational Logs
# Run on: security-core VM 220 (root)
# Script 7 of chapter 1 in this part

journalctl -u wazuh-indexer --since "2026-11-17" --no-pager | grep -Ei 'audit|compliance|securityanalytics|internalusers|rolesmapping|roles' | tail -80 | sed -E 's/(password|token|authorization)([=: ]+)[^ ,"]+/\1\2[REDACTED]/Ig'
