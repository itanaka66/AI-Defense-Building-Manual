# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 3: The Transfer-Only Account
# Section: 3.5 Permissions of the Public Key File
# Run on: VM 220
# Script 15 of chapter 3 in this part

journalctl -u ssh.service --since "5 minutes ago" --no-pager | tail -n 40
