# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 2: Why the Collector Could Not Read After the Switch
# Section: 2.1 The Collector's Log Around the Switch
# Run on: VM 220
# Script 1 of chapter 2 in this part

journalctl -u wazuh-collector.service --since "2026-11-20 23:55:00" --until "2026-11-21 00:15:00" --no-pager -o short-iso
