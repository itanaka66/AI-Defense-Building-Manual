# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 1: Checking Through the API
# Section: 1.3 All Indices
# Run on: security-core VM 220 (root)
# Script 5 of chapter 1 in this part

journalctl -u wazuh-indexer --since "2026-11-20 00:00:00" --no-pager -o cat | grep -Ei 'audit|compliance|auditlog|opensearch.security.audit|security audit' | sed -E 's/(password|token|authorization)([=: ]+)[^ ]+/\1\2[REDACTED]/Ig' | tail -n 40
