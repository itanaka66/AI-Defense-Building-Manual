# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 1: The Recovery API Test
# Section: 1.2 Fixing a Working Copy
# Run on: VM 230
# Script 6 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: update the authentication mock to the identity form with a principal
# Changes: working copy in /var/tmp only

sed -i -e 's/return_value=True/return_value={"token_id": self.token_id, "principal_id": "recovery-operator"}/g' -e 's/return_value=False/return_value=None/g' /var/tmp/test_recovery_api_principal.py
