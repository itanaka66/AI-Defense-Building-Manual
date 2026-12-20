# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 6: Starting and Checking Connections
# Section: 6.1 Starting
# Run on: security-core VM 220 (root)
# Script 2 of chapter 6 in this part

ss -lntp '( sport = :8765 )' && echo && journalctl -u ai-defense-relay.service -n 20 --no-pager
