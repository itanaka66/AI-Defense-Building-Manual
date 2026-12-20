# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 143 — Chapter 3: The Analysis History and Dependency History Tests
# Section: 3.3 Placing the Analysis History Test
# Run on: VM 230
# Script 11 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the verified Analysis History test
# Changes: test file only. The original backup is kept

install -o root -g root -m 644 /var/tmp/test_analysis_history_policy_production.py /opt/ai-defense-manager/tests/test_analysis_history_policy.py
