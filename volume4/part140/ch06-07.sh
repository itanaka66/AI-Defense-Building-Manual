# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 6: Authentication
# Run on: VM 230
# Script 7 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the verified API authentication module to production
# Changes: replaces production's api_auth.py. DB and services are not changed

install -o root -g ai-defense -m 640 /var/tmp/api_auth.production.py /opt/ai-defense-manager/app/core/api_auth.py
