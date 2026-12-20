# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 1: Creating a Dedicated Account on LXC401
# Section: 1.2 Creating the Account
# Run on: PVE host
# Script 2 of chapter 1 in this part

pct exec 401 -- useradd --system --user-group --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin firewall-executor
