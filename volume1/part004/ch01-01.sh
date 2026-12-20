# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 1: Auditing the Running Collector
# Section: 1.1 Checking the Second Half of the Code
# Run on: security-core VM 220 (root)
# Script 1 of chapter 1 in this part

sed -n '187,383p' \
  /usr/local/lib/wazuh-collector/collector.py
