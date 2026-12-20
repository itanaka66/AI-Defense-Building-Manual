# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 4: Restarting the Service and Checking
# Section: 4.1 Restarting and Checking
# Run on: VM 230
# Script 4 of chapter 4 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: production API readiness check
# Changes: none (HTTP GET only)
curl -sS -i http://127.0.0.1:8000/ready
