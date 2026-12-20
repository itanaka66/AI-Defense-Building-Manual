# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 6: Authentication
# Run on: VM 230
# Script 6 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference between the production version and the verified staging version
# Changes: none (read-only)

diff -u /opt/ai-defense-manager/app/core/api_auth.py /var/tmp/api_auth.production.py
