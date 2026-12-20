# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 148 — Chapter 3: Putting It into Production
# Section: 3.3 Restarting
# Run on: VM 230
# Script 5 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: apply the production code with the Japanese output constraint
# Changes: restarts ai-defense-manager.service
systemctl restart ai-defense-manager
