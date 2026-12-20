# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 6: Authentication
# Run on: VM 230
# Script 1 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check where the authentication functions are called
# Changes: none (read-only)

grep -R -n -E 'verify_token|authenticate_token|require_identity|require_verifier' /opt/ai-defense-manager/app
