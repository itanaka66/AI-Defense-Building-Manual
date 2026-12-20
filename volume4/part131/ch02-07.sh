# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 2: Anomalies in the Response and Token Loading
# Section: 2.2 The Token File's Encoding
# Run on: VM 230
# Script 7 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the exception class of UnicodeDecodeError
# Changes: none

/opt/ai-defense-manager/venv/bin/python -c 'print(UnicodeDecodeError.__mro__)'
