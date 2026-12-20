# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 1: Enforcing HTTPS
# Section: 1.2 Checking HTTPS Again Right Before Communicating
# Run on: VM 230
# Script 6 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference and syntax of the relay service change
# Changes: none (except cache generation by py_compile)

diff -u /opt/ai-defense-manager/app/services/wazuh_relay.py /var/tmp/ai-defense-manager-shadow/app/services/wazuh_relay.py
