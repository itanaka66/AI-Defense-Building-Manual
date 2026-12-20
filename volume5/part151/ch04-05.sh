# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 4: Denying Forwarding (FORWARD) Too
# Section: 4.2 Setting FORWARD to drop
# Run on: PVE host
# Script 5 of chapter 4 in this part

pct exec 401 -- nft -f /etc/nftables.conf
