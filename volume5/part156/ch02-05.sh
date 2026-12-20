# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 156 — Chapter 2: Building the Module
# Section: 2.4 Fixing the Expiry Boundary
# Run on: LXC401
# Script 5 of chapter 2 in this part

sed -i 's/if current > token_expiry:/if current >= token_expiry:/' /usr/local/libexec/firewall_authorization.py
