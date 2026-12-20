# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 227 — Chapter 1: Checking the Current Layout
# Run on: LXC401
# Script 1 of chapter 1 in this part

find /usr/local/libexec -maxdepth 3 -type f -name 'firewall_nftables.py' -printf '%p %s bytes\n'
