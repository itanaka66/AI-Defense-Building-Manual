# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 6: The Recovery API Tests
# Run on: VM 230
# Script 6 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the principal-aware recovery tests
# Changes: new file only

install -o root -g root -m 644 /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py /opt/ai-defense-manager/tests/test_recovery_api_principal.py
