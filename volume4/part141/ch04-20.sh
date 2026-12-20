# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.4 Registering the Router
# Run on: VM 230
# Script 20 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the import and router registration positions in main.py
# Changes: none

sed -n '78,100p' /opt/ai-defense-manager/app/main.py && sed -n '118,136p' /opt/ai-defense-manager/app/main.py
