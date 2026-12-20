# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 143 — Chapter 3: The Analysis History and Dependency History Tests
# Section: 3.3 Placing the Analysis History Test
# Run on: VM 230
# Script 8 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the syntax and imports of the temporary file
# Changes: only the temporary cache created by py_compile

grep -n '^import sqlite3$' /var/tmp/test_analysis_history_policy.production.py && /var/tmp/aidm-test-venv/bin/python -m py_compile /var/tmp/test_analysis_history_policy.production.py
