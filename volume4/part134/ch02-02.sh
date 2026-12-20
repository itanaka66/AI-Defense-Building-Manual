# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 134 — Chapter 2: Fixing the Initialization
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the shadow backup is identical to the original file
# Changes: none

sha256sum /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py.pre-fk-migration
