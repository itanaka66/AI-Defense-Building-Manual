# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 6: Checking the SSH Log
# Run on: VM 230
# Script 1 of chapter 6 in this part

journalctl -u ssh.service --since "24 hours ago" --no-pager | grep -Ei 'Accepted|Failed|Invalid user|authentication failure|Connection closed|Disconnected|maximum authentication attempts'
