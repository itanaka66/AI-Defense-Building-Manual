# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 2: Putting in the Firewall Settings
# Section: 2.4 Checking the Syntax
# Run on: PVE host
# Script 5 of chapter 2 in this part

pct exec 401 -- nft -c -f /etc/nftables.conf
