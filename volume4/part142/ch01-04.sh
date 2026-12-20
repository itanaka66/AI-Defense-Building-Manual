# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 1: The Test Environment
# Section: 1.1 Tests Do Not Touch the Production DB
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check fixed DB path references in all tests
# Changes: none

grep -R -n --include='*.py' -E '(/opt/ai-defense-manager/data/ai-defense\.db|DB_PATH\s*=|patch\.object\(.*DB_PATH|patch\(.*DB_PATH)' /opt/ai-defense-manager/tests
