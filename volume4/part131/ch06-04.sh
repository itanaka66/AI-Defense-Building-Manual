# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 6: Strengthening the Test Checks
# Section: 6.1 Checking What Was Sent in the Success Test
# Run on: VM 230
# Script 4 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: syntax check and check of the change difference
# Changes: none

/opt/ai-defense-manager/venv/bin/python -m py_compile /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py && diff -u /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py.pre-request-assertions /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py
