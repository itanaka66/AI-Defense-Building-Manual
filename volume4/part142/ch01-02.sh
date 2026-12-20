# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 1: The Test Environment
# Section: 1.1 Tests Do Not Touch the Production DB
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: list the related test files
# Changes: none

find /opt/ai-defense-manager/tests -maxdepth 1 -type f -name 'test_*.py' -printf '%f\n' | sort
