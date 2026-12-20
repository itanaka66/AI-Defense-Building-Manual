# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 6: Initial OS Setup
# Section: 6.4 Checking the Network Settings
# Run on: security-core VM 220 (root)
# Script 9 of chapter 6 in this part

ip -br addr
ip route
ping -c 3 192.168.1.254
