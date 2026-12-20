# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 6: Verifying and Registering the Host Key
# Section: 6.2 Fetching It from VM 230 and Comparing
# Run on: VM 230
# Script 3 of chapter 6 in this part

ssh-keyscan -t ed25519 192.168.0.250 2>/dev/null > /tmp/firewall-executor_hostkey
