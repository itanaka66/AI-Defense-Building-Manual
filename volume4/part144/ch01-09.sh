# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 1: The Recovery API Test
# Section: 1.2 Fixing a Working Copy
# Run on: VM 230
# Script 9 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the expected arguments of the recovery service call to six
# Changes: working copy in /var/tmp only

sed -i '94i\            "recovery-operator",' /var/tmp/test_recovery_api_principal.py
