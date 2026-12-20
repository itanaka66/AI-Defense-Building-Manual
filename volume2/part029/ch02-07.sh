# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 29 — Chapter 2: Rewriting the Read Position
# Section: 2.4 Starting It
# Run on: VM 220
# Script 7 of chapter 2 in this part

journalctl -u wazuh-collector.service -n 60 --no-pager -o short-iso
