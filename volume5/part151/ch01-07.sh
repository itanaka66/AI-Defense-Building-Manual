# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 1: Examining LXC401
# Section: 1.4 Where NPM's Settings Are
# Run on: PVE host
# Script 7 of chapter 1 in this part

pct exec 401 -- find /data/nginx -maxdepth 2 -type f -printf '%P\n' | sort
