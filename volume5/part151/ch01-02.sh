# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 1: Examining LXC401
# Section: 1.2 Firewall Product and Current Rules
# Run on: PVE host
# Script 2 of chapter 1 in this part

pct exec 401 -- sh -c 'command -v ufw; command -v nft; command -v iptables; systemctl is-active ufw firewalld nftables 2>/dev/null'
