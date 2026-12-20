# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 29 — Chapter 2: Rewriting the Read Position
# Section: 2.4 Starting It
# Run on: VM 220
# Script 8 of chapter 2 in this part

journalctl -u wazuh-collector.service --since "2026-11-21 10:45:00" --no-pager -o short-iso | tail -n 40
