# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 1: Creating the State DB
# Section: 1.1 Location
# Run on: LXC401
# Script 1 of chapter 1 in this part

test ! -e /var/lib/firewall-executor/state.db && echo "DB_PATH_AVAILABLE" || echo "DB_PATH_ALREADY_EXISTS"
