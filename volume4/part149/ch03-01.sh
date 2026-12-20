# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 149 — Chapter 3: Real Wazuh Alerts
# Section: 3.1 The Wazuh API
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the route definitions of the Wazuh integration API
# Changes: none (source reading only)
grep -R -nE 'wazuh|alerts|OpenSearch' /opt/ai-defense-manager/app/api /opt/ai-defense-manager/app/services
