# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 2: Anomalies in the Response and Token Loading
# Section: 2.2 The Token File's Encoding
# Run on: VM 230
# Script 9 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the change to exception handling when reading the token
# Changes: none

sed -n '148,160p' /var/tmp/ai-defense-manager-shadow/app/services/wazuh_relay.py
