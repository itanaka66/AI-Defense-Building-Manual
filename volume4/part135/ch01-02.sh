# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 1: Tests for 503 on DB Failure
# Section: 1.1 The Execution API
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the backup is identical and the end of the test file
# Changes: none

cmp -s /var/tmp/ai-defense-manager-shadow/tests/test_execution_api.py /var/tmp/ai-defense-manager-shadow/tests/test_execution_api.py.pre-db-error-test && echo "backup_match: yes" && tail -n 24 /var/tmp/ai-defense-manager-shadow/tests/test_execution_api.py
