# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 4: Starting the Service
# Section: 4.1 Starting
# Run on: VM 230
# Script 2 of chapter 4 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the startup state of the production service
# Changes: none (status check only)
systemctl is-active ai-defense-manager
