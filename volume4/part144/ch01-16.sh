# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 1: The Recovery API Test
# Section: 1.3 Placing It in Production
# Run on: VM 230
# Script 16 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the principal-aware Recovery API test
# Changes: test file only. The original is backed up

install -o root -g root -m 644 /var/tmp/test_recovery_api_principal.py /opt/ai-defense-manager/tests/test_recovery_api.py
