# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.4 Registering the Router
# Run on: VM 230
# Script 19 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the main.py difference between production and the shadow
# Changes: none

diff -u /opt/ai-defense-manager/app/main.py /var/tmp/ai-defense-manager-shadow/app/main.py
