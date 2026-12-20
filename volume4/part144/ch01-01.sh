# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 1: The Recovery API Test
# Section: 1.1 Cause of the Failures
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the authentication and DB setup of the existing Recovery API test
# Changes: none

sed -n '1,220p' /opt/ai-defense-manager/tests/test_recovery_api.py
