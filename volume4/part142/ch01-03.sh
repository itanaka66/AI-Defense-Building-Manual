# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 1: The Test Environment
# Section: 1.1 Tests Do Not Touch the Production DB
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check DB isolation of the dependency history tests
# Changes: none

sed -n '1,155p' /opt/ai-defense-manager/tests/test_dependency_history.py
