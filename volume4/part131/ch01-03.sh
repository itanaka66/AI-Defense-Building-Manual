# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 1: Enforcing HTTPS
# Section: 1.1 Requiring HTTPS in the Settings
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the content and difference of the added HTTPS validator
# Changes: none

sed -n '1,100p' /var/tmp/ai-defense-manager-shadow/app/core/config.py
