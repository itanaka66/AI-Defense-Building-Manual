# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 24 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the indentation of the overlong reason test
# Changes: staging file in /var/tmp only

sed -i '/response = self.post(reason="x" \* 1001)/s/^        /            /' /var/tmp/test_action_approval_principal.py
