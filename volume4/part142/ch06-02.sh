# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 6: The Recovery API Tests
# Run on: VM 230
# Script 2 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: identify the shadow recovery-related tests
# Changes: none

find /var/tmp/ai-defense-manager-shadow/tests -maxdepth 1 -type f -iname '*recover*' -printf '%f\n'
