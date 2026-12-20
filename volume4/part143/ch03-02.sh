# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 143 — Chapter 3: The Analysis History and Dependency History Tests
# Section: 3.1 Differences from the Shadow Versions
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference in the Dependency History API authentication fixture
# Changes: none

diff -u /opt/ai-defense-manager/tests/test_dependency_history_api.py /var/tmp/ai-defense-manager-shadow/tests/test_dependency_history_api.py
