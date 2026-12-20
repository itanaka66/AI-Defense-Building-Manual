# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 29 — Chapter 1: Looking for the Previous File
# Section: 1.5 The Mechanism That Prevents Duplicates
# Run on: VM 220
# Script 13 of chapter 1 in this part

grep -n -A45 -B15 'UniqueViolation\|def process_line' /usr/local/lib/wazuh-collector/collector.py
