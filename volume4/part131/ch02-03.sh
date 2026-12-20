# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 2: Anomalies in the Response and Token Loading
# Section: 2.1 The Shape of the Response JSON
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the result of inserting the JSON response check
# Changes: none

sed -n '175,205p' /var/tmp/ai-defense-manager-shadow/app/services/wazuh_relay.py
