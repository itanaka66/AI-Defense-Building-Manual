# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 1: Creating a Dedicated Account on LXC401
# Section: 1.3 Key Directory and Home Directory
# Run on: PVE host
# Script 6 of chapter 1 in this part

pct exec 401 -- install -d -o firewall-executor -g firewall-executor -m 700 /var/lib/firewall-executor/.ssh
