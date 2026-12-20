# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 1: Tests for 503 on DB Failure
# Section: 1.1 The Execution API
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the execution API test file before changing it
# Changes: creates 1 backup of the shadow test file

cp -a /var/tmp/ai-defense-manager-shadow/tests/test_execution_api.py /var/tmp/ai-defense-manager-shadow/tests/test_execution_api.py.pre-db-error-test
