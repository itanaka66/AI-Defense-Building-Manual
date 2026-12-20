# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 143 — Chapter 3: The Analysis History and Dependency History Tests
# Section: 3.4 Placing the Dependency History Test
# Run on: VM 230
# Script 13 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the original Dependency History API test
# Changes: creates 1 backup file

cp -a /opt/ai-defense-manager/tests/test_dependency_history_api.py /opt/ai-defense-manager/tests/test_dependency_history_api.py.pre-principal
