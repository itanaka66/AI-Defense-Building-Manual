# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 3: Preparing a Patch for Production
# Section: 3.3 Shadow Tests and Records
# Run on: VM 230
# Script 7 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: record the identifying hash of the independent patch
# Changes: none (read-only)

sha256sum /var/tmp/ai-defense-action-type.patch
