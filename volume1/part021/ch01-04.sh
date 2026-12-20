# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 1: The Current State of SSH
# Run on: VM 230
# Script 4 of chapter 1 in this part

journalctl -u ssh.service --since "24 hours ago" --no-pager | grep -Ei 'Accepted|Failed|Invalid user|authentication failure|Connection closed' | tail -30
