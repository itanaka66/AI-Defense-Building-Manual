# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 9 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the SQL syntax of the audit_logs definition
# Changes: staging file in /var/tmp only

sed -i '/^[[:space:]]*reason TEXT$/s/$/,/' /var/tmp/test_action_approval_principal.py
