# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 2: The Analysis API and Wazuh API Tests
# Section: 2.3 Fixing the Calls in the Analysis API Test
# Run on: VM 230
# Script 7 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the argument definition of the Wazuh analysis function
# Changes: none

grep -n -B4 -A12 'def analyze_wazuh_events' /opt/ai-defense-manager/app/api/wazuh.py
