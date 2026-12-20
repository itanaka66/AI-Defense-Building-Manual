# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 136 — Chapter 2: Matching the Test Tables
# Section: 2.1 The Gateway Tests
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check whether the audit log principal assertions exist
# Changes: none

sed -n '1665,1710p' /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py
