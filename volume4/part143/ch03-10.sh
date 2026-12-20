# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 143 — Chapter 3: The Analysis History and Dependency History Tests
# Section: 3.3 Placing the Analysis History Test
# Run on: VM 230
# Script 10 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: rename the temporary file to a name pytest can handle
# Changes: file name in /var/tmp only

mv /var/tmp/test_analysis_history_policy.production.py /var/tmp/test_analysis_history_policy_production.py
