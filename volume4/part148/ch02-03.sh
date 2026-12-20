# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 148 — Chapter 2: Fixing and Confirming in the Shadow
# Section: 2.2 Confirming with Real Inference
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the input schema needed for the shadow real-inference test
# Changes: none (read-only)
sed -n '1,180p' /var/tmp/ai-defense-manager-shadow/app/schemas/analysis.py
