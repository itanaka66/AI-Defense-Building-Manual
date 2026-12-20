# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 1: Enforcing HTTPS
# Section: 1.2 Checking HTTPS Again Right Before Communicating
# Run on: VM 230
# Script 7 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the Python syntax of the shadow's Wazuh relay service
# Changes: generates py_compile cache in the shadow

/opt/ai-defense-manager/venv/bin/python -m py_compile /var/tmp/ai-defense-manager-shadow/app/services/wazuh_relay.py /var/tmp/ai-defense-manager-shadow/app/core/config.py
