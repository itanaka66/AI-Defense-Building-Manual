# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 3: Preparing a Patch for Production
# Section: 3.3 Shadow Tests and Records
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm that the production file is unchanged
# Changes: none (read-only)

sha256sum \
  /opt/ai-defense-manager/app/services/execution_gateway.py
