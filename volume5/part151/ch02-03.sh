# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 2: Putting in the Firewall Settings
# Section: 2.2 Saving the Current Settings
# Run on: PVE host
# Script 3 of chapter 2 in this part

pct exec 401 -- cp -a /etc/nftables.conf /etc/nftables.conf.pre-firewall-20261209
