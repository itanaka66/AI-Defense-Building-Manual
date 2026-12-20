# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 4: Recording the State Before the Switch
# Section: 4.3 Service and Storage Status
# Run on: VM 220
# Script 3 of chapter 4 in this part

journalctl -u wazuh-collector.service --since "2026-11-21 12:45:00 UTC" --no-pager | grep -Ei 'starting|connected|insert|duplicate|error|exception|rotation|warning' | tail -60
