# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 132 — Chapter 2: Tests for the Request Body Size Limit
# Section: 2.1 Creating the Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the RequestBodyLimitMiddleware implementation with line numbers
# Changes: none

nl -ba /var/tmp/ai-defense-manager-shadow/app/main.py | sed -n '1,115p'
