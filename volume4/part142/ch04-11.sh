# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 11 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: re-check the action approval service unit tests
# Changes: none

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager/venv/lib/python3.12/site-packages:/var/tmp /var/tmp/aidm-test-venv/bin/python -m pytest -q /var/tmp/test_action_approval_principal.py -k 'TestActionApproval'
