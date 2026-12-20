# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 132 — Chapter 2: Tests for the Request Body Size Limit
# Section: 2.2 Making the Rejection Message Match the Limit
# Run on: VM 230
# Script 6 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the shadow's main.py before fixing it
# Changes: creates 1 new backup file in the shadow

cp -a /var/tmp/ai-defense-manager-shadow/app/main.py /var/tmp/ai-defense-manager-shadow/app/main.py.pre-dynamic-body-limit-message
