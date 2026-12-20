# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 6: Strengthening the Test Checks
# Section: 6.1 Checking What Was Sent in the Success Test
# Run on: VM 230
# Script 2 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the existence and size of the test file and backup
# Changes: none

ls -l /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py*
