# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 6: Starting and Checking Connections
# Section: 6.1 Starting
# Run on: security-core VM 220 (root)
# Script 1 of chapter 6 in this part

systemctl start ai-defense-relay.service && systemctl status ai-defense-relay.service --no-pager -l
