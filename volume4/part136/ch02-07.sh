# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 136 — Chapter 2: Matching the Test Tables
# Section: 2.2 The Execution API Tests
# Run on: VM 230
# Script 7 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check DB initialization and the audit_logs definition in the execution API tests
# Changes: none

grep -n -A 18 -B 5 'CREATE TABLE audit_logs' /var/tmp/ai-defense-manager-shadow/tests/test_execution_api.py
