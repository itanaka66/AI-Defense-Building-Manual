# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 6: Strengthening the Test Checks
# Section: 6.1 Checking What Was Sent in the Success Test
# Run on: VM 230
# Script 5 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root (tests run as the ai-defense user)
# Purpose: regression check of the relay and dependency monitoring tests
# Changes: none

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_wazuh_relay tests.test_wazuh_relay_http tests.test_dependency_monitor tests.test_dependency_monitor_relay -v'
