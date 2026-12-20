# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 4: Restarting the Service and Checking
# Section: 4.1 Restarting and Checking
# Run on: VM 230
# Script 2 of chapter 4 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check that the production service is running
# Changes: none (status check only)
systemctl is-active ai-defense-manager
