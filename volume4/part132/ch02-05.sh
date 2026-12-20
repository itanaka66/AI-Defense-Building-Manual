# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 132 — Chapter 2: Tests for the Request Body Size Limit
# Section: 2.2 Making the Rejection Message Match the Limit
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check RequestBodyLimitMiddleware's limit check and rejection response
# Changes: none

sed -n '1,90p' /var/tmp/ai-defense-manager-shadow/app/main.py
