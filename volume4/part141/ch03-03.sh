# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 3: The Analysis API
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: stage the shadow analysis API
# Changes: creates 1 file in /var/tmp

cp /var/tmp/ai-defense-manager-shadow/app/api/analysis.py /var/tmp/analysis.production.py
