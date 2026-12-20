# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 4: Restarting the Service and Checking
# Section: 4.1 Restarting and Checking
# Run on: VM 230
# Script 1 of chapter 4 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: apply the fixed code to production
# Changes: restarts ai-defense-manager.service
systemctl restart ai-defense-manager
