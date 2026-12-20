# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 3: Tests for the Relay Communication
# Section: 3.1 Creating the Tests
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the creation state and end of the new HTTP test file
# Changes: none

stat -c '%A %U:%G %s bytes %n' /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py && tail -n 15 /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py
