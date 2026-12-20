# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 3: Checks After Applying
# Section: 3.3 IPv6
# Run on: PVE host
# Script 7 of chapter 3 in this part

pct exec 401 -- ping -6 -c 3 -W 2 2606:4700:4700::1111
