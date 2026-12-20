# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 1: The Test Environment
# Section: 1.1 Tests Do Not Touch the Production DB
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production test layout and test files
# Changes: none

find /opt/ai-defense-manager -maxdepth 2 -type d -name 'tests' -print
