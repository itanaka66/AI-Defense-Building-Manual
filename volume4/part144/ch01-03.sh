# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 1: The Recovery API Test
# Section: 1.1 Cause of the Failures
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the implementation of authenticate_token
# Changes: none (read-only)

grep -n -A85 '^def authenticate_token' /opt/ai-defense-manager/app/services/api_tokens.py
