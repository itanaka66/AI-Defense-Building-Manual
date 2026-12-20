# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 130 — Chapter 3: Authentication and Tokens
# Section: 3.1 Reviewing the Differences
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check source differences of the authentication base between production and the shadow
# Changes: none

diff -u /opt/ai-defense-manager/app/core/api_auth.py /var/tmp/ai-defense-manager-shadow/app/core/api_auth.py
