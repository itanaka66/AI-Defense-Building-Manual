# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 132 — Chapter 1: Inventory of API Authentication
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check route registration and public endpoints in the FastAPI app
# Changes: none

sed -n '1,280p' /var/tmp/ai-defense-manager-shadow/app/main.py
