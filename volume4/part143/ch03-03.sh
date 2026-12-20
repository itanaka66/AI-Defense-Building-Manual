# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 143 — Chapter 3: The Analysis History and Dependency History Tests
# Section: 3.1 Differences from the Shadow Versions
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference in the Analysis History test fixture
# Changes: none

diff -u /opt/ai-defense-manager/tests/test_analysis_history_policy.py /var/tmp/ai-defense-manager-shadow/tests/test_analysis_history_policy.py
