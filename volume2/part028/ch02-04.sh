# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 28 — Chapter 2: The Collector Had Stopped
# Section: 2.2 The First Cause
# Run on: security-core VM 220 (root)
# Script 4 of chapter 2 in this part

journalctl -u wazuh-collector.service -n 50 --no-pager -o short-iso
