# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 143 — Chapter 3: The Analysis History and Dependency History Tests
# Section: 3.2 Running Shadow-Version Tests Against the Production Source
# Run on: VM 230
# Script 5 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the original Analysis History test
# Changes: creates a new backup file

cp -a /opt/ai-defense-manager/tests/test_analysis_history_policy.py /opt/ai-defense-manager/tests/test_analysis_history_policy.py.pre-principal
