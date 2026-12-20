# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 1: The VM 230 Side
# Section: 1.2 The Code and Settings That Call the Relay
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && grep -n -B 3 -A 5 -E 'wazuh_relay_(base_url|ca_file|token_file|timeout_seconds)' app/core/config.py
