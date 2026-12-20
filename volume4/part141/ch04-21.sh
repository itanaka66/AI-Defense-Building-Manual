# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.4 Registering the Router
# Run on: VM 230
# Script 21 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up main.py before changing it
# Changes: creates 1 backup file

cp -a /opt/ai-defense-manager/app/main.py /opt/ai-defense-manager/app/main.py.pre-execution-verifications
