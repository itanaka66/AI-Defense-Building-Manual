# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 148 — Chapter 2: Fixing and Confirming in the Shadow
# Section: 2.2 Confirming with Real Inference
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the SecurityEvent input fields for the real-inference test
# Changes: none (read-only)
sed -n '1,200p' /var/tmp/ai-defense-manager-shadow/app/schemas/security_event.py
