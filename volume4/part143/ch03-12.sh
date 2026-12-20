# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 143 — Chapter 3: The Analysis History and Dependency History Tests
# Section: 3.4 Placing the Dependency History Test
# Run on: VM 230
# Script 12 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the backup destination for the Dependency History API test
# Changes: none

test ! -e /opt/ai-defense-manager/tests/test_dependency_history_api.py.pre-principal && echo "Backup path is available"
