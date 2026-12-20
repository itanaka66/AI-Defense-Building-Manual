# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 30 — Chapter 3: Applying the Fix
# Section: 3.3 Checking the Connection
# Run on: VM 220
# Script 11 of chapter 3 in this part

journalctl -u wazuh-collector.service --since "2026-11-21 11:09:11 UTC" --no-pager | grep -E 'ERROR|WARNING|PostgreSQL connection established|Alert processing failed|Duplicate alert skipped'
