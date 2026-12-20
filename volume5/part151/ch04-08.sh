# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 4: Denying Forwarding (FORWARD) Too
# Section: 4.3 Checking the Configuration File
# Run on: PVE host
# Script 8 of chapter 4 in this part

pct exec 401 -- grep -nE 'chain (input|forward|output)|policy|ip saddr|tcp dport' /etc/nftables.conf
