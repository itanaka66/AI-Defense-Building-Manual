# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 4: Denying Forwarding (FORWARD) Too
# Section: 4.1 IP Forwarding Status
# Run on: PVE host
# Script 1 of chapter 4 in this part

pct exec 401 -- sysctl net.ipv4.ip_forward net.ipv6.conf.all.forwarding
