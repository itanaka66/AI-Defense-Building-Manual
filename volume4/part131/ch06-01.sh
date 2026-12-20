# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 6: Strengthening the Test Checks
# Section: 6.1 Checking What Was Sent in the Success Test
# Run on: VM 230
# Script 1 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the Wazuh relay HTTP test before changing it
# Changes: creates 1 backup file in the shadow. No change to production

cp -p /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py.pre-request-assertions
