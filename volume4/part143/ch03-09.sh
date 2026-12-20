# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 143 — Chapter 3: The Analysis History and Dependency History Tests
# Section: 3.3 Placing the Analysis History Test
# Run on: VM 230
# Script 9 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the scope of changes in the temporary file
# Changes: none

diff -u /var/tmp/ai-defense-manager-shadow/tests/test_analysis_history_policy.py /var/tmp/test_analysis_history_policy.production.py
