# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 1: Guaranteeing No Duplicates
# Section: 1.1 How Event IDs Are Implemented
# Run on: security-core VM 220 (root)
# Script 1 of chapter 1 in this part

echo "=== EVENT ID IMPLEMENTATION ==="

grep -n -B 8 -A 18 \
  -E 'event_id|UniqueViolation|23505|ON CONFLICT' \
  /usr/local/lib/wazuh-collector/collector.py
