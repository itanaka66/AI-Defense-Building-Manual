# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 4: Putting the Public Key on LXC401
# Section: 4.1 Location
# Run on: LXC401
# Script 1 of chapter 4 in this part

test ! -e /etc/firewall-executor && echo "PUBLIC_KEY_DIR_AVAILABLE" || echo "PUBLIC_KEY_DIR_ALREADY_EXISTS"
